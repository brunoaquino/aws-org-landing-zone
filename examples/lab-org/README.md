# Lab organization

Apply the repository root, not this folder. This directory is the variable contract for a disposable lab: four member accounts, baseline SCPs, optional org trail.

1. Copy [`terraform.tfvars.example`](../../terraform.tfvars.example) to `../../terraform.tfvars`.
2. Keep `vend_accounts = false` and `create_organization_trail = false` until you have real mailboxes and a unique bucket name.
3. From the repository root:

```bash
terraform init -backend=false
terraform plan -var-file=terraform.tfvars
```

Do not apply unreviewed to an Organization that already has production accounts. Destroying this stack will not close member accounts unless you set `close_accounts_on_deletion` — leave that false.

Expected first apply (OUs + SCPs only): Security, Workloads, Suspended, and the policies under `policies/`. No accounts. No trail. That is the cheap lab. Control Tower is the expensive one.
