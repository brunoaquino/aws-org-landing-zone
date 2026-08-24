module "service_control_policies" {
  count  = var.attach_service_control_policies && var.create_organizational_units ? 1 : 0
  source = "./modules/service-control-policies"

  policies = local.service_control_policies
  ou_ids   = local.ou_ids
}
