variable "region" {
  description = "AWS region"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name (prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
}

variable "public_subnets" {
  description = "Map of public subnets"
  type = map(object({
    cidr = string
    az   = string
  }))
  default = {}
}

variable "ssh_location" {
  description = "SSH access CIDR"
  type        = string
}

variable "backend_image_uri" {
  description = "URI of the Backend Docker image in ECR"
  type        = string
}

variable "frontend_image_uri" {
  description = "URI of the Frontend Docker image in ECR"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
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

variable "db_root_password" {
  description = "Database root password"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}
