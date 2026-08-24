variable "accounts" {
  description = "Member accounts to create, keyed by a stable alias. for_each uses the key so removing prod does not reshuffle dev."
  type = map(object({
    name    = string
    email   = string
    ou      = string
    purpose = optional(string)
  }))
}

variable "ou_ids" {
  description = "Map of OU key to OU ID. Must contain every accounts[*].ou."
  type        = map(string)
}

variable "role_name" {
  description = "OrganizationAccountAccessRole name created in the member account. AWS only honors this on create."
  type        = string
}

variable "iam_user_access_to_billing" {
  description = "ALLOW or DENY IAM user access to billing in the new account."
  type        = string
}

variable "close_on_deletion" {
  description = "Close the AWS account when this resource is destroyed. Keep false unless you intend to close it."
  type        = bool
}

variable "tags" {
  description = "Base tags merged with AccountKey and OU."
  type        = map(string)
  default     = {}
}
