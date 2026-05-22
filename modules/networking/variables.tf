variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "public_subnets" {
  description = "Public subnet definitions keyed by name"
  type = map(object({
    cidr = string
    az   = string
  }))
}

variable "project_name" {
  description = "Name of the project for tagging"
  type        = string
}
