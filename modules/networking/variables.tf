variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets"
  type        = map(object({
    az = string
    cidr = string
  }))
}

variable "project_name" {
  description = "Name of the project for tagging"
  type        = bool
}