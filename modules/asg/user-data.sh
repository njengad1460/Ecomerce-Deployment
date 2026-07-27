#!/bin/bash
# Force recreation 1
set -e
exec > /var/log/user-data.log 2>&1  # log everything for debugging

# Install Docker from official repo
apt-get update -y
apt-get install -y ca-certificates curl gnupg unzip python3

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

systemctl start docker
systemctl enable docker
usermod -aG docker ubuntu

# Install AWS CLI v2 for x86_64 instances (t2/t3 families use amd64)
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install

# Pull secrets from Secrets Manager
SECRETS=$(aws secretsmanager get-secret-value \
  --secret-id "${secret_id}" \
  --region ${region} \
  --query SecretString \
  --output text)

DB_ROOT_PASSWORD=$(echo $SECRETS | python3 -c "import sys,json; print(json.load(sys.stdin)['DB_ROOT_PASSWORD'])")
DB_PASSWORD=$(echo $SECRETS | python3 -c "import sys,json; print(json.load(sys.stdin)['DB_PASSWORD'])")

# Validate secrets were actually fetched
if [ -z "$DB_ROOT_PASSWORD" ] || [ -z "$DB_PASSWORD" ]; then
  echo "ERROR: Failed to fetch secrets from Secrets Manager"
  exit 1
fi

# Authenticate Docker to ECR
REGISTRY=$(echo "${backend_image_uri}" | cut -d'/' -f1)
aws ecr get-login-password --region ${region} | docker login --username AWS --password-stdin $REGISTRY

# Create init directory and sql schema
mkdir -p /home/ubuntu/init
cat << 'EOF' > /home/ubuntu/init/sql_schema.sql
-- init/01_schema.sql
CREATE DATABASE IF NOT EXISTS sky_survey_db;
USE sky_survey_db;

CREATE TABLE surveys (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE questions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    survey_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    question_type ENUM('short_text', 'long_text', 'email', 'choice', 'file') NOT NULL,
    question_text TEXT NOT NULL,
    description TEXT,
    is_required BOOLEAN DEFAULT FALSE,
    is_multiple_choice BOOLEAN DEFAULT FALSE,
    max_file_size INT NULL,
    max_file_size_unit VARCHAR(10) NULL,
    file_format VARCHAR(50) NULL,
    FOREIGN KEY (survey_id) REFERENCES surveys(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE question_options (
    id INT AUTO_INCREMENT PRIMARY KEY,
    question_id INT NOT NULL,
    option_value VARCHAR(255) NOT NULL,
    option_text VARCHAR(255) NOT NULL,
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE responses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    survey_id INT NOT NULL,
    cognito_user_id VARCHAR(255) NOT NULL,
    email_address VARCHAR(255) NOT NULL,
    date_responded TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (survey_id) REFERENCES surveys(id) ON DELETE CASCADE,
    INDEX idx_email (email_address)
) ENGINE=InnoDB;

CREATE TABLE answers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    response_id INT NOT NULL,
    question_id INT NOT NULL,
    answer_text TEXT NULL,
    FOREIGN KEY (response_id) REFERENCES responses(id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE answer_options (
    id INT AUTO_INCREMENT PRIMARY KEY,
    answer_id INT NOT NULL,
    option_id INT NOT NULL,
    FOREIGN KEY (answer_id) REFERENCES answers(id) ON DELETE CASCADE,
    FOREIGN KEY (option_id) REFERENCES question_options(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE certificates (
    id INT AUTO_INCREMENT PRIMARY KEY,
    answer_id INT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    s3_key VARCHAR(512) NOT NULL,
    FOREIGN KEY (answer_id) REFERENCES answers(id) ON DELETE CASCADE
) ENGINE=InnoDB;
EOF
chown -R ubuntu:ubuntu /home/ubuntu/init

# Create .env file for docker-compose
# Additional app-level secrets (COGNITO, S3, etc.) should be stored in
# Secrets Manager and fetched here, or injected via additional templatefile vars.
cat <<EOF > /home/ubuntu/.env
DB_HOST=database
DB_USER=survey_user
DB_PASSWORD=$DB_PASSWORD
DB_NAME=sky_survey_db
DB_PORT=3306
NODE_ENV=production
PORT=3000
AWS_REGION=${region}
COGNITO_USER_POOL_ID=${cognito_user_pool_id}
COGNITO_CLIENT_ID=${cognito_client_id}
ADMIN_GROUP_NAMES=${admin_group_names}
S3_BUCKET_NAME=${s3_bucket_name}
AWS_S3_BUCKET_NAME=${s3_bucket_name}
EOF

chmod 600 /home/ubuntu/.env
chown ubuntu:ubuntu /home/ubuntu/.env

# Create nginx.conf
mkdir -p /home/ubuntu/nginx
cat << 'EOF' > /home/ubuntu/nginx/nginx.conf
server {
    listen 80;

    location /api/ {
        proxy_pass http://api:3000/api/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }

    location / {
        proxy_pass http://web:80/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
EOF
chown -R ubuntu:ubuntu /home/ubuntu/nginx

# Create docker-compose.yml
cat <<EOF > /home/ubuntu/docker-compose.yml
version: '3.8'
services:
  database:
    image: mysql:8.0
    container_name: sky-survey-db
    restart: unless-stopped
    command: >
      --innodb-buffer-pool-size=128M
      --innodb-log-buffer-size=8M
      --max-connections=50
      --performance-schema=OFF
      --skip-host-cache
      --skip-name-resolve
    mem_limit: 350m
    environment:
      MYSQL_ROOT_PASSWORD: "$DB_ROOT_PASSWORD"
      MYSQL_USER: survey_user
      MYSQL_PASSWORD: "$DB_PASSWORD"
      MYSQL_DATABASE: sky_survey_db
    ports:
      - "3306:3306"
    volumes:
      - db_data:/var/lib/mysql
      - /home/ubuntu/init/sql_schema.sql:/docker-entrypoint-initdb.d/01_schema.sql
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "127.0.0.1", "--silent"]
      interval: 5s
      timeout: 10s
      retries: 15
      start_period: 60s
    networks:
      - sky-network

  api:
    image: ${backend_image_uri}
    container_name: sky-survey-api
    restart: unless-stopped
    depends_on:
      database:
        condition: service_healthy
    env_file:
      - /home/ubuntu/.env
    networks:
      - sky-network

  web:
    image: ${frontend_image_uri}
    container_name: sky-survey-web
    restart: unless-stopped
    depends_on:
      - api
    env_file:
      - /home/ubuntu/.env
    networks:
      - sky-network
      
  nginx:
    image: nginx:alpine
    container_name: sky-survey-nginx
    restart: unless-stopped
    depends_on:
      - api
      - web
    ports:
      - "80:80"
    volumes:
      - /home/ubuntu/nginx/nginx.conf:/etc/nginx/conf.d/default.conf:ro
    networks:
      - sky-network

  watchtower:
    image: containrrr/watchtower
    container_name: watchtower
    restart: unless-stopped
    environment:
      - AWS_REGION=${region}
      - WATCHTOWER_POLL_INTERVAL=300
      - WATCHTOWER_CLEANUP=true
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock

volumes:
  db_data:
    driver: local

networks:
  sky-network:
    driver: bridge
EOF

chown ubuntu:ubuntu /home/ubuntu/docker-compose.yml

cd /home/ubuntu
echo "--- Starting Docker Compose ---" >> /var/log/user-data.log
docker compose up -d 2>&1 | tee -a /var/log/user-data.log
echo "--- Docker Compose Exit Code: $? ---" >> /var/log/user-data.log

# Wait and report container status
sleep 30
echo "--- Container Status After 30s ---" >> /var/log/user-data.log
docker ps -a >> /var/log/user-data.log
echo "--- Docker Images Present ---" >> /var/log/user-data.log
docker images >> /var/log/user-data.log
echo "--- user-data.sh COMPLETE ---" >> /var/log/user-data.log
