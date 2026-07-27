resource "aws_secretsmanager_secret" "database_secret" {
  name        = "${var.project_name}-db-secret-${var.environment}"
  description = "Database secret for ${var.project_name} ${var.environment}"

  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "database_secret_version" {
  secret_id = aws_secretsmanager_secret.database_secret.id
  
  secret_string = jsonencode({
    DB_ROOT_PASSWORD = "to be updated directly from secret manager"
    DB_PASSWORD      = "to be updated directly from secret manager"
  })

  lifecycle {
    ignore_changes = [
      secret_string,
    ]
  }
}
