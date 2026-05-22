output "vpc_id" {
  value = module.networking.vpc_id
}

output "cloudfront_url" {
  value       = "https://${module.cdn_serverless.cloudfront_domain_name}"
  description = "The URL of the CDN providing content delivery optimized for Kenya"
}

output "origin_public_dns" {
  value       = module.asg.public_dns
  description = "Public DNS name of the EC2 origin server"
}

output "origin_public_ip" {
  value       = module.asg.public_ip
  description = "Public IP address of the EC2 origin server"
}
