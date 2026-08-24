mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111111111111"
      arn        = "arn:aws:iam::111111111111:user/lab"
      user_id    = "AIDALABEXAMPLE"
    }
  }
}

variables {
  aws_region                      = "us-east-1"
  create_organization             = false
  organization_id                 = "o-exampleorgid"
  organization_root_id            = "r-exampleroot"
  create_organizational_units     = true
  create_suspended_ou             = true
  attach_service_control_policies = true
  vend_accounts                   = false
  create_organization_trail       = false
  allowed_regions                 = ["us-east-1", "sa-east-1"]
  member_accounts = {
    shared = {
      name    = "shared-services"
      email   = "aws-lab-shared@example.com"
      ou      = "security"
      purpose = "identity-and-tooling"
    }
    dev = {
      name  = "workload-dev"
      email = "aws-lab-dev@example.com"
      ou    = "workloads"
    }
    hml = {
      name  = "workload-hml"
      email = "aws-lab-hml@example.com"
      ou    = "workloads"
    }
    prod = {
      name  = "workload-prod"
      email = "aws-lab-prod@example.com"
      ou    = "workloads"
    }
  }
}

run "baseline_scps_are_minimal_and_ou_scoped" {
  command = plan

  assert {
    condition     = local.organization_id == "o-exampleorgid"
    error_message = "Tests must use the placeholder organization ID, never a production org."
  }

  assert {
    condition     = length(local.service_control_policies) == 5
    error_message = "Expected the four working SCPs plus deny-all on Suspended. A larger pack needs an ADR."
  }

  assert {
    condition     = !contains(keys(local.service_control_policies), "deny-public-s3")
    error_message = "Public S3 does not belong in this SCP pack."
  }

  assert {
    condition = strcontains(
      local.service_control_policies["deny-leave-organization"].content,
      "organizations:LeaveOrganization",
    )
    error_message = "LeaveOrganization must be denied."
  }

  assert {
    condition = strcontains(
      local.service_control_policies["deny-cloudtrail-tamper"].content,
      "cloudtrail:StopLogging",
    )
    error_message = "StopLogging must be denied."
  }

  assert {
    condition = !strcontains(
      local.service_control_policies["deny-cloudtrail-tamper"].content,
      "cloudtrail:UpdateTrail",
    )
    error_message = "UpdateTrail must stay allowed so a trail can be repaired."
  }

  assert {
    condition = (
      length(local.service_control_policies["restrict-regions"].target_ou_keys) == 1 &&
      contains(local.service_control_policies["restrict-regions"].target_ou_keys, "workloads")
    )
    error_message = "The region SCP attaches only to Workloads, not Security or root."
  }

  assert {
    condition = (
      length(local.service_control_policies["deny-leave-organization"].target_ou_keys) == 2 &&
      contains(local.service_control_policies["deny-leave-organization"].target_ou_keys, "security") &&
      contains(local.service_control_policies["deny-leave-organization"].target_ou_keys, "workloads")
    )
    error_message = "Baseline SCPs attach to Security and Workloads only — not the organization root."
  }
}

run "vending_stays_off_with_placeholder_emails" {
  command = plan

  assert {
    condition     = length(local.accounts_to_vend) == 0
    error_message = "Placeholder @example.com accounts must not be vended while vend_accounts is false."
  }
}

run "refuses_example_emails_when_vending" {
  command = plan

  variables {
    vend_accounts = true
  }

  expect_failures = [
    check.no_placeholder_emails_when_vending,
  ]
}

run "region_template_encodes_allowlist" {
  command = plan

  assert {
    condition     = strcontains(local.region_scp_content, "us-east-1")
    error_message = "Region SCP must include us-east-1."
  }

  assert {
    condition     = strcontains(local.region_scp_content, "sa-east-1")
    error_message = "Region SCP must include sa-east-1."
  }

  assert {
    condition     = strcontains(local.region_scp_content, "aws:RequestedRegion")
    error_message = "Region SCP must key off aws:RequestedRegion."
  }
}
