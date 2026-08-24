module "organization_cloudtrail" {
  count  = var.create_organization_trail ? 1 : 0
  source = "./modules/organization-cloudtrail"

  trail_name      = var.cloudtrail_name
  bucket_name     = coalesce(var.cloudtrail_bucket_name, "unused-when-trail-disabled")
  organization_id = local.organization_id
  home_region     = var.aws_region
  account_id      = data.aws_caller_identity.management.account_id
  retention_days  = var.cloudtrail_log_retention_days
  force_destroy   = var.cloudtrail_bucket_force_destroy
  tags            = var.tags
}
