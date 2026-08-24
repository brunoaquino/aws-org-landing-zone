module "organizational_units" {
  count  = var.create_organizational_units ? 1 : 0
  source = "./modules/organizational-units"

  organization_root_id = local.organization_root_id
  create_suspended_ou  = var.create_suspended_ou
  tags                 = var.tags
}
