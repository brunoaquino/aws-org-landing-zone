variable "trail_name" {
  description = "Organization CloudTrail name."
  type        = string
}

variable "bucket_name" {
  description = "S3 bucket that receives organization CloudTrail objects."
  type        = string
}

variable "organization_id" {
  description = "Organization ID used in the bucket policy prefix AWSLogs/<org-id>/."
  type        = string
}

variable "home_region" {
  description = "Home region of the trail. The aws_cloudtrail resource must live here."
  type        = string
}

variable "account_id" {
  description = "Management account ID that owns the trail. Placeholder in docs: 111111111111."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit AWS account ID."
  }
}

variable "retention_days" {
  description = "Expire current log objects after this many days."
  type        = number
}

variable "force_destroy" {
  description = "Empty the bucket on destroy. False unless this is a disposable lab."
  type        = bool
}

variable "tags" {
  description = "Tags for the bucket and the trail."
  type        = map(string)
  default     = {}
}
