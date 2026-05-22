variable "project_name" {
  description = "Project name"
  type = string
}

variable "instance_type" {
  description = "EC2 instance type for the Auto Scaling Group"
  type = string
}

variable "subnet_id" {
  description = "ID of the subnet where the Auto Scaling Group will be launched"
  type = list(string)
}
variable "ec2_sg_id" {
  description = "ID of the security group for EC2 instances"
  type = string
}
variable "target_group_arn" {
  description = "ARN of the target group for the Auto Scaling Group"
  type = string
}
variable "backed_target_group_arn" {
  description = "ARN of the target group for the Auto Scaling Group"
  type = string
}

variable "min_size" {
  description = "Minimum number of instances in the Auto Scaling Group"
  type = number
}

variable "max_size" {
  description = "Maximum number of instances in the Auto Scaling Group"
  type = number
}

variable "desired_capacity" {
  description = "Desired number of instances in the Auto Scaling Group"
  type = number
}

variable "enable_auto_scaling" {
  description = "Whether to enable auto scaling based on CPU utilization"
  type = bool
  default = false
}

variable "iami_instance_profile_name" {
  description = "Name of the IAM instance profile for EC2 instances to access ECR and Secrets Manager"
  type = string
}

variable "backend_image_uri" {
  description = "URI of the Docker image in ECR for the backend application"
  type = string
}

variable "frontend_image_uri" {
  description = "URI of the Docker image in ECR for the frontend application"
  type = string
}

variable "region" {
  description = "AWS region for the Auto Scaling Group"
  type = string
}

variable "secret_id" {
  description = "ID of the secret in AWS Secrets Manager for database credentials"
  type        = string
}