# Service control policies in this repository

JSON here is what Terraform attaches. The list of what **did not** go into an SCP lives in the root [README](../README.md#what-did-not-go-into-the-scp). Read that before adding a Deny.

| File | Attached to | Intent |
|---|---|---|
| `deny-leave-organization.json` | Security + Workloads | A member account cannot walk out of the blast-radius boundary |
| `deny-cloudtrail-tamper.json` | Security + Workloads | Stop / delete / empty selectors. `UpdateTrail` is intentionally allowed |
| `deny-root-account.json` | Security + Workloads | Account root user is not an operator |
| `restrict-regions.json.tftpl` | Workloads only | Regional APIs stay in `allowed_regions` |
| `deny-all-suspended.json` | Suspended | Quarantine. Move first, investigate second |

These files are reviewable without an AWS account. That is the point of keeping them as JSON, not only as `jsonencode` buried in HCL.
