output "ec2_sg_id" {
  value       = aws_security_group.ec2_sg.id
  description = "ID of the security group for EC2 instances"
}

output "ec2_instance_profile_name" {
  value       = aws_iam_instance_profile.ec2_instance_profile.name
  description = "Name of the IAM instance profile for EC2 instances to access ECR and Secrets Manager"
}