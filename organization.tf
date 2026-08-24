resource "aws_organizations_organization" "management" {
  count = var.create_organization ? 1 : 0

  feature_set = "ALL"

  aws_service_access_principals = [
    "cloudtrail.amazonaws.com",
  ]

  enabled_policy_types = [
    "SERVICE_CONTROL_POLICY",
  ]
}

data "aws_organizations_organization" "current" {
  count = local.lookup_existing_organization ? 1 : 0
}

data "aws_caller_identity" "management" {}

check "organization_identity_is_known" {
  assert {
    condition     = local.organization_id != null && local.organization_root_id != null
    error_message = "Set create_organization = true, or pass organization_id and organization_root_id, or allow a live Organizations lookup."
  }
}

check "trail_bucket_name_when_enabled" {
  assert {
    condition     = !var.create_organization_trail || var.cloudtrail_bucket_name != null
    error_message = "create_organization_trail requires cloudtrail_bucket_name."
  }
}

check "no_placeholder_emails_when_vending" {
  assert {
    condition = !var.vend_accounts || alltrue([
      for account in var.member_accounts : !endswith(lower(account.email), "@example.com")
    ])
    error_message = "Replace every @example.com mailbox before vend_accounts = true. AWS will not deliver the handshake there."
  }
}
