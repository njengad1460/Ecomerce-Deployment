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
