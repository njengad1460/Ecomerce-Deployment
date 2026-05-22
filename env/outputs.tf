output "vpc_id" {
  value = module.networking.vpc_id
}

output "cloudfront_url" {
  value       = "https://${module.cdn.cloudfront_domain_name}"
  description = "The URL of the CDN providing content delivery optimized for Kenya"
}
