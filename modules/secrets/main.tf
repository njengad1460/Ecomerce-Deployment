resource "aws_secretsmanager_secret" "database_secret" {
  name        = "${var.project_name}-db-secret-${var.environment}"
  description = "Database secret for ${var.project_name} ${var.environment}"
  
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "database_secret_version" {
  secret_id     = aws_secretsmanager_secret.database_secret.id
  secret_string = jsonencode({
    username = "admin"
    password = "change_me_in_aws_console"
    host     = "localhost"
    port     = 5432
    dbname   = "ecommerce"
  })
}
