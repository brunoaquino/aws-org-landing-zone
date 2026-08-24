resource "aws_organizations_account" "member" {
  for_each = var.accounts

  name                       = each.value.name
  email                      = each.value.email
  parent_id                  = var.ou_ids[each.value.ou]
  role_name                  = var.role_name
  iam_user_access_to_billing = var.iam_user_access_to_billing
  close_on_deletion          = var.close_on_deletion

  tags = merge(var.tags, {
    AccountKey = each.key
    OU         = each.value.ou
    Purpose    = coalesce(each.value.purpose, each.key)
  })

  lifecycle {
    ignore_changes = [role_name]

    precondition {
      condition     = contains(keys(var.ou_ids), each.value.ou)
      error_message = "Account ${each.key} references unknown OU '${each.value.ou}'. Known keys: ${join(", ", keys(var.ou_ids))}."
    }

    precondition {
      condition     = !endswith(lower(each.value.email), "@example.com")
      error_message = "Account ${each.key} still uses an @example.com mailbox. Replace it before vending. AWS will not deliver the handshake there, and this repo refuses placeholder emails on apply."
    }
  }
}
