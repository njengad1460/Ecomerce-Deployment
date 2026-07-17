variable "project_name" {
  description = "Project name"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet where the EC2 instance will be launched"
  type        = string
}

variable "ec2_sg_id" {
  description = "ID of the security group for the EC2 instance"
  type        = string
}

variable "iam_instance_profile_name" {
  description = "Name of the IAM instance profile for EC2"
  type        = string
}

variable "backend_image_uri" {
  description = "URI of the backend Docker image in ECR"
  type        = string
}

variable "frontend_image_uri" {
  description = "URI of the frontend Docker image in ECR"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "secret_id" {
  description = "ID of the secret in AWS Secrets Manager"
  type        = string
}

variable "key_name" {
  description = "Optional EC2 key pair name for SSH access"
  type        = string
  default     = null
}

variable "cognito_user_pool_id" {
  description = "Cognito User Pool ID for API JWT auth"
  type        = string
}

variable "cognito_client_id" {
  description = "Cognito App Client ID"
  type        = string
}

variable "admin_group_names" {
  description = "Comma-separated list of Cognito admin group names"
  type        = string
  default     = "admin,Admin,Admins"
}

variable "s3_bucket_name" {
  description = "S3 bucket name for certificate file uploads"
  type        = string
}
