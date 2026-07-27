data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

resource "aws_instance" "app" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids      = [var.ec2_sg_id]
  iam_instance_profile        = var.iam_instance_profile_name
  key_name                    = var.key_name
  user_data_replace_on_change = true

  user_data = templatefile("${path.module}/user-data.sh", {
    project_name         = var.project_name
    secret_id            = var.secret_id
    region               = var.region
    backend_image_uri    = var.backend_image_uri
    frontend_image_uri   = var.frontend_image_uri
    cognito_user_pool_id = var.cognito_user_pool_id
    cognito_client_id    = var.cognito_client_id
    admin_group_names    = var.admin_group_names
    s3_bucket_name       = var.s3_bucket_name
  })

  tags = {
    Name = "${var.project_name}-instance"
  }
}