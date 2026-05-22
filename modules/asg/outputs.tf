output "instance_id" {
  value       = aws_instance.app.id
  description = "ID of the application EC2 instance"
}

output "public_ip" {
  value       = aws_instance.app.public_ip
  description = "Public IP address of the application EC2 instance"
}

output "public_dns" {
  value       = aws_instance.app.public_dns
  description = "Public DNS name of the application EC2 instance"
}
