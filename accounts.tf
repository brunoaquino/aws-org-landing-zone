module "account_vending" {
  count  = var.vend_accounts && length(local.accounts_to_vend) > 0 ? 1 : 0
  source = "./modules/account-vending"

  accounts                   = local.accounts_to_vend
  ou_ids                     = local.ou_ids
  role_name                  = var.account_access_role_name
  iam_user_access_to_billing = var.iam_user_access_to_billing
  close_on_deletion          = var.close_accounts_on_deletion
  tags                       = var.tags
}
