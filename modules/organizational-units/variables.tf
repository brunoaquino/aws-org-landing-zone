variable "organization_root_id" {
  description = "Parent root ID (r-...) for the landing-zone OUs."
  type        = string

  validation {
    condition     = can(regex("^r-[a-z0-9]{4,32}$", var.organization_root_id))
    error_message = "organization_root_id must look like r- followed by 4-32 lowercase letters or digits."
  }
}

variable "create_suspended_ou" {
  description = "Create the Suspended OU used as a quarantine target."
  type        = bool
}

variable "tags" {
  description = "Tags applied to each OU."
  type        = map(string)
  default     = {}
}
