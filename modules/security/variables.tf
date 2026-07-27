variable "vpc_id" {
  description = "ID of the VPC where security groups will be created"
  type        = string
}

variable "project_name" {
  description = "Name of the project for tagging"
  type        = string
}
variable "ssh_location" {
  description = "CIDR block for SSH access (e.g., your IP address with /32)"
  type        = string
}

variable "secret_id" {
  description = "ID of the secret in AWS Secrets Manager for database credentials"
  type        = string
}

variable "secret_arn" {
  description = "ARN of the secret in AWS Secrets Manager for database credentials"
  type        = string
}

variable "s3_bucket_name" {
  description = "Name of the S3 bucket for certificate uploads"
  type        = string
}
