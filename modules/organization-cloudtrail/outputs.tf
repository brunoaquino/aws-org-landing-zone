output "trail_arn" {
  description = "Organization CloudTrail ARN."
  value       = aws_cloudtrail.organization.arn
}

output "trail_home_region" {
  description = "Home region of the trail."
  value       = aws_cloudtrail.organization.home_region
}

output "bucket_id" {
  description = "S3 bucket name that receives the trail."
  value       = aws_s3_bucket.organization_trail.id
}

output "bucket_arn" {
  description = "S3 bucket ARN that receives the trail."
  value       = aws_s3_bucket.organization_trail.arn
}
