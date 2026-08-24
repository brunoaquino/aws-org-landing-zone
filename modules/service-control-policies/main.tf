locals {
  attachments = merge([
    for policy_key, policy in var.policies : {
      for ou_key in policy.target_ou_keys :
      "${policy_key}/${ou_key}" => {
        policy_key = policy_key
        ou_key     = ou_key
      }
    }
  ]...)
}

resource "aws_organizations_policy" "scp" {
  for_each = var.policies

  name        = each.key
  description = each.value.description
  type        = "SERVICE_CONTROL_POLICY"
  content     = each.value.content
}

resource "aws_organizations_policy_attachment" "scp" {
  for_each = local.attachments

  policy_id = aws_organizations_policy.scp[each.value.policy_key].id
  target_id = var.ou_ids[each.value.ou_key]

  lifecycle {
    precondition {
      condition     = contains(keys(var.ou_ids), each.value.ou_key)
      error_message = "SCP ${each.value.policy_key} targets unknown OU '${each.value.ou_key}'."
    }
  }
}
