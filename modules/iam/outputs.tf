output "instance_profile_name" {
  description = "Name of the EC2 instance profile"
  value       = var.create_iam_roles ? aws_iam_instance_profile.ec2_instance[0].name : ""
}

output "ec2_instance_role_arn" {
  description = "ARN of the EC2 instance role"
  value       = var.create_iam_roles ? aws_iam_role.ec2_instance[0].arn : ""
}

output "ec2_instance_role_name" {
  description = "Name of the EC2 instance role"
  value       = var.create_iam_roles ? aws_iam_role.ec2_instance[0].name : ""
}

output "lambda_role_arn" {
  description = "ARN of the Lambda execution role"
  value       = var.create_iam_roles ? aws_iam_role.lambda_execution[0].arn : ""
}

output "lambda_role_name" {
  description = "Name of the Lambda execution role"
  value       = var.create_iam_roles ? aws_iam_role.lambda_execution[0].name : ""
}
