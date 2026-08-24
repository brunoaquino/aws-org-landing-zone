resource "aws_organizations_organizational_unit" "security" {
  name      = "Security"
  parent_id = var.organization_root_id
  tags      = merge(var.tags, { OU = "security" })
}

resource "aws_organizations_organizational_unit" "workloads" {
  name      = "Workloads"
  parent_id = var.organization_root_id
  tags      = merge(var.tags, { OU = "workloads" })
}

resource "aws_organizations_organizational_unit" "suspended" {
  count = var.create_suspended_ou ? 1 : 0

  name      = "Suspended"
  parent_id = var.organization_root_id
  tags      = merge(var.tags, { OU = "suspended" })
}
