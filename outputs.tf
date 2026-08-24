output "organization_id" {
  description = "AWS Organization ID. Placeholder in tests and examples: o-exampleorgid. Not a production org."
  value       = local.organization_id
}

output "organization_root_id" {
  description = "Organization root ID used as the parent of the Security, Workloads, and Suspended OUs."
  value       = local.organization_root_id
}

output "ou_ids" {
  description = "Map of OU key (security, workloads, suspended) to OU ID."
  value       = local.ou_ids
}

output "service_control_policy_ids" {
  description = "SCP names to policy IDs. Empty when attach_service_control_policies is false."
  value       = var.attach_service_control_policies && var.create_organizational_units ? module.service_control_policies[0].policy_ids : {}
}

output "member_account_ids" {
  description = "Vended account alias to account ID. Empty unless vend_accounts is true."
  value       = var.vend_accounts && length(local.accounts_to_vend) > 0 ? module.account_vending[0].account_ids : {}
}

output "cloudtrail_arn" {
  description = "Organization trail ARN. Null when the trail is not created."
  value       = var.create_organization_trail ? module.organization_cloudtrail[0].trail_arn : null
}

output "cloudtrail_bucket_id" {
  description = "S3 bucket that receives organization CloudTrail. Null when the trail is not created."
  value       = var.create_organization_trail ? module.organization_cloudtrail[0].bucket_id : null
}

output "scp_inventory" {
  description = "What this stack attaches, and which OU each policy lands on. The README lists what is deliberately absent."
  value = {
    for name, policy in local.service_control_policies :
    name => policy.target_ou_keys
  }
}
