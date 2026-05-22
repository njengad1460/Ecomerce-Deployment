variable "project_name" {
  description = "Project name"
  type        = string
}

variable "origin_domain_name" {
  description = "Public DNS name of the origin server"
  type        = string
}

variable "wait_for_deployment" {
  description = "Whether Terraform should wait for the CloudFront distribution to finish deploying globally"
  type        = bool
  default     = false
}

variable "retain_on_delete" {
  description = "Whether Terraform should disable and forget old CloudFront distributions instead of waiting for full deletion"
  type        = bool
  default     = true
}
