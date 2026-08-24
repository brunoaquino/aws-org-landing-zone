output "policy_ids" {
  description = "SCP name to policy ID."
  value       = { for key, policy in aws_organizations_policy.scp : key => policy.id }
}

output "policy_arns" {
  description = "SCP name to policy ARN."
  value       = { for key, policy in aws_organizations_policy.scp : key => policy.arn }
}
