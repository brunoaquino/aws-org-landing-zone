variable "aws_region" {
  description = "Home region for the provider and the organization CloudTrail. IAM and Organizations stay global."
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]+$", var.aws_region))
    error_message = "aws_region must be a valid AWS region name, e.g. us-east-1 or sa-east-1."
  }
}

variable "create_organization" {
  description = "Create a new AWS Organization in this account. Leave false and pass organization_id + organization_root_id when the org already exists. Creating an org is not a lab toggle you flip twice."
  type        = bool
  default     = false
}

variable "organization_id" {
  description = "Existing Organization ID (o-...). Required when create_organization is false and you do not want a live lookup. Placeholder: o-exampleorgid."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.organization_id == null || can(regex("^o-[a-z0-9]{10,32}$", var.organization_id))
    error_message = "organization_id must look like o- followed by 10-32 lowercase letters or digits."
  }
}

variable "organization_root_id" {
  description = "Existing Organization root ID (r-...). Required when create_organization is false and you do not want a live lookup. Placeholder: r-exampleroot."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.organization_root_id == null || can(regex("^r-[a-z0-9]{4,32}$", var.organization_root_id))
    error_message = "organization_root_id must look like r- followed by 4-32 lowercase letters or digits."
  }
}

variable "create_organizational_units" {
  description = "Create the Security, Workloads, and optional Suspended OUs under the organization root."
  type        = bool
  default     = true
}

variable "create_suspended_ou" {
  description = "Create an empty Suspended OU with a deny-all SCP. Build the quarantine path before you need it."
  type        = bool
  default     = true
}

variable "attach_service_control_policies" {
  description = "Create the baseline SCPs and attach them to OUs. Never attach these to the organization root from this module."
  type        = bool
  default     = true
}

variable "allowed_regions" {
  description = "Regions permitted by the workloads SCP. IAM, Organizations, Billing, STS, and Support stay global via NotAction."
  type        = list(string)
  default     = ["us-east-1", "sa-east-1"]

  validation {
    condition = length(var.allowed_regions) > 0 && alltrue([
      for region in var.allowed_regions : can(regex("^[a-z]{2}-[a-z]+-[0-9]+$", region))
    ])
    error_message = "allowed_regions must contain at least one valid AWS region name."
  }
}

variable "vend_accounts" {
  description = "Create member accounts from member_accounts. Default false: vending is irreversible enough that it must be explicit. Emails must not be @example.com."
  type        = bool
  default     = false
}

variable "member_accounts" {
  description = "Accounts to vend, keyed by a stable alias (shared, dev, hml, prod). ou must be security, workloads, or suspended."
  type = map(object({
    name    = string
    email   = string
    ou      = string
    purpose = optional(string)
  }))
  default = {}

  validation {
    condition = alltrue([
      for account in var.member_accounts : contains(["security", "workloads", "suspended"], account.ou)
    ])
    error_message = "Each member account ou must be security, workloads, or suspended."
  }

  validation {
    condition = alltrue([
      for account in var.member_accounts : can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", account.email))
    ])
    error_message = "Each member account email must be a valid email address. AWS requires a unique mailbox per account."
  }
}

variable "account_access_role_name" {
  description = "IAM role created in each new member account for the management account. Only set on account create."
  type        = string
  default     = "OrganizationAccountAccessRole"

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9+=,.@_-]{0,63}$", var.account_access_role_name))
    error_message = "account_access_role_name must be a valid IAM role name."
  }
}

variable "iam_user_access_to_billing" {
  description = "Whether IAM users in a new member account can access billing. DENY unless you have a reason."
  type        = string
  default     = "DENY"

  validation {
    condition     = contains(["ALLOW", "DENY"], var.iam_user_access_to_billing)
    error_message = "iam_user_access_to_billing must be ALLOW or DENY."
  }
}

variable "close_accounts_on_deletion" {
  description = "Close member accounts when Terraform destroys them. Leave false. Closing is quota-limited and easy to regret."
  type        = bool
  default     = false
}

variable "create_organization_trail" {
  description = "Create a multi-region organization CloudTrail and its log bucket in this account. Lab default: management account hosts the bucket. Production should move the bucket to a log-archive account."
  type        = bool
  default     = false
}

variable "cloudtrail_name" {
  description = "Name of the organization trail. Members cannot stop an organization trail; this name is still a contract."
  type        = string
  default     = "org-management-events"

  validation {
    condition     = can(regex("^[A-Za-z0-9._-]{3,128}$", var.cloudtrail_name))
    error_message = "cloudtrail_name must be 3-128 characters: letters, digits, period, underscore, or hyphen."
  }
}

variable "cloudtrail_bucket_name" {
  description = "Globally unique S3 bucket for organization CloudTrail. Required when create_organization_trail is true. No production org IDs as names."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.cloudtrail_bucket_name == null || can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.cloudtrail_bucket_name))
    error_message = "cloudtrail_bucket_name must be a valid S3 bucket name."
  }
}

variable "cloudtrail_log_retention_days" {
  description = "Expire current CloudTrail objects after this many days. Lab default is short. Raise it when you have a retention ticket, not a guess."
  type        = number
  default     = 90

  validation {
    condition     = var.cloudtrail_log_retention_days >= 30 && var.cloudtrail_log_retention_days <= 3650
    error_message = "cloudtrail_log_retention_days must be between 30 and 3650."
  }
}

variable "cloudtrail_bucket_force_destroy" {
  description = "Allow Terraform to empty the trail bucket on destroy. False unless this is a disposable lab."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied via the provider default_tags and merged onto Organization resources that support tags."
  type        = map(string)
  default = {
    Project   = "aws-org-landing-zone"
    ManagedBy = "terraform"
  }
}
