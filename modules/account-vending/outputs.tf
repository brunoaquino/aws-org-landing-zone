output "account_ids" {
  description = "Account alias to 12-digit account ID."
  value       = { for key, account in aws_organizations_account.member : key => account.id }
}

output "account_arns" {
  description = "Account alias to account ARN."
  value       = { for key, account in aws_organizations_account.member : key => account.arn }
}
