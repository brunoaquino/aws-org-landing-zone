variable "policies" {
  description = "SCP name to document, JSON content, and OU keys to attach. Keys stay static so for_each does not wait for OU IDs."
  type = map(object({
    description    = string
    content        = string
    target_ou_keys = list(string)
  }))
}

variable "ou_ids" {
  description = "OU key to Organizations OU ID. Values may be unknown at plan; keys must already exist."
  type        = map(string)
}
