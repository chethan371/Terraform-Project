output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.main.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.main.arn
}

output "bucket_region" {
  description = "Region of the S3 bucket"
  value       = aws_s3_bucket.main.region
}

output "bucket_domain_name" {
  description = "Domain name of the S3 bucket"
  value       = aws_s3_bucket.main.bucket_regional_domain_name
}

output "log_bucket_name" {
  description = "Name of the S3 logging bucket"
  value       = aws_s3_bucket.log.id
}

output "log_bucket_arn" {
  description = "ARN of the S3 logging bucket"
  value       = aws_s3_bucket.log.arn
}
