output "ou_ids" {
  description = "OU key to Organizations OU ID."
  value = merge(
    {
      security  = aws_organizations_organizational_unit.security.id
      workloads = aws_organizations_organizational_unit.workloads.id
    },
    var.create_suspended_ou ? {
      suspended = aws_organizations_organizational_unit.suspended[0].id
    } : {},
  )
}
