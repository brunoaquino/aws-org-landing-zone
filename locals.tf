locals {
  lookup_existing_organization = !var.create_organization && (var.organization_id == null || var.organization_root_id == null)

  organization_id = coalesce(
    var.organization_id,
    try(aws_organizations_organization.management[0].id, null),
    try(data.aws_organizations_organization.current[0].id, null),
  )

  organization_root_id = coalesce(
    var.organization_root_id,
    try(aws_organizations_organization.management[0].roots[0].id, null),
    try(data.aws_organizations_organization.current[0].roots[0].id, null),
  )

  ou_ids = var.create_organizational_units ? module.organizational_units[0].ou_ids : {}

  region_scp_content = templatefile("${path.module}/policies/restrict-regions.json.tftpl", {
    allowed_regions = jsonencode(var.allowed_regions)
  })

  baseline_scp_ou_keys = ["security", "workloads"]

  service_control_policies = var.attach_service_control_policies ? merge(
    {
      deny-leave-organization = {
        description    = "Member accounts cannot leave the organization. Isolation is not optional."
        content        = file("${path.module}/policies/deny-leave-organization.json")
        target_ou_keys = local.baseline_scp_ou_keys
      }
      deny-cloudtrail-tamper = {
        description    = "StopLogging, DeleteTrail, and emptying event selectors are denied. UpdateTrail stays allowed so a broken trail can be repaired."
        content        = file("${path.module}/policies/deny-cloudtrail-tamper.json")
        target_ou_keys = local.baseline_scp_ou_keys
      }
      deny-root-account = {
        description    = "The account root user is denied. Break-glass is an IAM role in Shared Services, not the root password."
        content        = file("${path.module}/policies/deny-root-account.json")
        target_ou_keys = local.baseline_scp_ou_keys
      }
      restrict-regions = {
        description    = "Workloads may call regional APIs only in allowed_regions. Not attached to Security: Shared Services still needs us-east-1 for ACM and CloudFront."
        content        = local.region_scp_content
        target_ou_keys = ["workloads"]
      }
    },
    var.create_suspended_ou ? {
      deny-all-suspended = {
        description    = "Quarantine. Move a compromised account here. Nothing else is in this policy on purpose."
        content        = file("${path.module}/policies/deny-all-suspended.json")
        target_ou_keys = ["suspended"]
      }
    } : {},
  ) : {}

  has_placeholder_account_email = anytrue([
    for account in var.member_accounts : endswith(lower(account.email), "@example.com")
  ])

  accounts_to_vend = var.vend_accounts && !local.has_placeholder_account_email ? var.member_accounts : {}
}
