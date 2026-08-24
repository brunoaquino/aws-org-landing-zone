# aws-org-landing-zone

DEV / HML / PROD / Shared Services as **separate AWS accounts**. A handful of SCPs. One organization CloudTrail. No Control Tower.

Blast radius has a price. You pay extra accounts and a trail bucket so a leaked key in DEV cannot mint in PROD. You do **not** pay Control Tower's Config recorder in every account and region to learn that lesson in a lab.

Bruno Carvalho de Aquino — architecture / AWS / platform. I did not invent cost, incident, or lead-time numbers for this README.

## Problem

A single AWS account with four VPCs is not four environments. It is one IAM universe, one billing surprise, and one `AdministratorAccess` away from a production outage. The usual reaction is to buy Control Tower, enable every mandatory guardrail, and discover the bill is the guardrail.

The other failure mode is the opposite: an Organization with no SCPs, no org trail, and workloads still in the management account. The org chart exists. The blast radius does not.

This repository is the floor I actually use to start: four member accounts, two working OUs plus a quarantine OU, four deny-lists I can explain, and one multi-region organization trail for **management** events.

## Constraints

- Terraform `>= 1.10`, AWS provider `>= 5.80, < 7.0`. Written against Terraform 1.14.x.
- Apply only from the **management** account, with a reviewed `terraform plan`. This stack can create accounts and attach SCPs. That is not a sandbox apply.
- `create_organization`, `vend_accounts`, and `create_organization_trail` default to **false**. The JSON and the modules are real; turning them on is a conscious act.
- Placeholders only: `o-exampleorgid`, `r-exampleroot`, `111111111111`, `aws-lab-*@example.com`. No production organization IDs.
- No long-lived access keys in this repo. Use SSO or an OIDC role you already trust.
- Remote state is not hardcoded. Copy `backend.tf.example`. Organization state is as sensitive as the org chart.
- Closing accounts on destroy is off. `close_accounts_on_deletion = false`.

## Architecture

```mermaid
flowchart TB
  subgraph management ["Management account — do not run workloads"]
    org["Organizations<br/>feature_set ALL"]
    trail["Org CloudTrail<br/>multi-region · management events"]
    state["Terraform state bucket<br/>not in this module"]
  end

  subgraph security ["Security OU"]
    shared["Shared Services<br/>identity · CI · tooling"]
  end

  subgraph workloads ["Workloads OU"]
    dev["DEV"]
    hml["HML"]
    prod["PROD"]
  end

  subgraph suspended ["Suspended OU"]
    quarantine["empty until you move a burned account"]
  end

  logs["S3 trail bucket<br/>lab: management account<br/>prod: log-archive account"]

  org --> security
  org --> workloads
  org --> suspended
  trail --> logs

  scpBaseline["SCP: deny leave · deny trail tamper · deny root"] --> security
  scpBaseline --> workloads
  scpRegion["SCP: region allowlist"] --> workloads
  scpDenyAll["SCP: deny all"] --> suspended
```

Accounts and OUs:

| Alias | OU | Job |
|---|---|---|
| Shared Services | Security | Identity, OIDC deploy roles, shared tooling. Not a place to hide production data. |
| DEV | Workloads | Break things. The SCP still forbids leaving the org and silencing the trail. |
| HML | Workloads | Homologation. Same controls as PROD, smaller blast radius. |
| PROD | Workloads | Production. Same SCP as DEV on purpose: the account boundary is the isolation, not a different deny-list. |
| — | Suspended | Quarantine. Deny all. Move first. |

SCPs attach to **OUs**, never to the organization root. The management account stays powerful enough to repair the org. That is the remaining blast radius. Do not put applications there.

## Blast radius has a price

| Choice | What you pay | What you buy |
|---|---|---|
| Four member accounts instead of one | Four account floors, four places to leave a forgotten NAT Gateway | A leaked DEV key does not inherit PROD IAM |
| Organization CloudTrail, management events only | S3 storage and LIST/PUT; no data-event surcharge | One trail every account cannot stop |
| Minimal SCPs | Policy review time, occasional "why was this API denied" | A deny-list you can defend in an incident review |
| Control Tower + mandatory guardrails | AWS Config per account per region, extra Lambda, Account Factory | A catalogue you did not write and will not trim |
| Workloads in the management account | Nothing today | The next incident owns the org |

I will not put a monthly USD figure here. The comparison that matters is qualitative and repeatable: **a lab Organization with four accounts and one trail is cheaper than Control Tower** because you did not turn on Config everywhere. The isolation is still real.

If a stakeholder wants Control Tower later, this OU layout still maps. You did not paint yourself into a custom snowflake.

## What did not go into the SCP

An SCP is a coarse ceiling. It is the wrong tool for most "governance" slides. These stayed out on purpose:

| Temptation | Why it is not here |
|---|---|
| Deny every service except an allow-list | One missed action locks a platform team out. FullAWSAccess minus a handwritten allow-list is how labs die. |
| Force encryption on every `Put*` | The action catalogue is incomplete the week after you write it. Use Config, RCP, or a pipeline policy when you have a ticket. |
| Require tags | SCP cannot express "this resource must have `Owner`". That is a tag policy, and even then it is advisory unless you add enforcement elsewhere. |
| Ban instance families / require Graviton | Fine-grained capacity policy belongs in the account, in Karpenter, or in a pipeline. An SCP will break a workshop and nobody will remember why. |
| Deny `iam:*` in DEV | DEV that cannot create a role is not DEV. Bound IAM with permission boundaries and OIDC roles, not an org-wide Deny. |
| Deny public S3 / `0.0.0.0/0` SSH | Correct instinct, wrong layer. That is Config or OPA on the plan. See a different repository (`policy-as-code`). |
| Network isolation (no IGW, no VPC peering) | A landing zone without a network module is unfinished. It is also not an SCP problem. TGW / hub-and-spoke is `multi-account-network`. |
| Budget ceilings | Budgets + alerts. An SCP that denies `ec2:RunInstances` when you are over budget does not exist. |
| Control Tower's full guardrail pack | That pack assumes Config. This lab does not. |
| `cloudtrail:UpdateTrail` | Denied Stop/Delete/empty selectors. Update stays so you can repair a trail without opening a break-glass hole. |
| Anything attached to the organization root | Root SCPs also hit the management account. I will not SCP the fire extinguisher. |
| Data events on the org trail | S3/Lambda data events are a cost decision, not a default. Turn them on when you can name the object that is worth it. |
| KMS-CMK on the trail bucket | SSE-S3 is enough for a lab trail. A CMK needs a key policy for `cloudtrail.amazonaws.com` and another thing to lose. |
| AWS SSO / IAM Identity Center | Real identity belongs here eventually. It is a second stack, not a silent extra in the first apply. |
| Account Factory for Terraform | AFT is an organization. This repo vends four accounts with `aws_organizations_account` and stops. |

If a control is not in that table and not in `policies/`, it does not exist. Do not assume GuardDuty, Security Hub, or Config because "landing zone" appeared in the title.

## Trade-offs I accepted

| Choice | What I gave up | Why I kept it |
|---|---|---|
| Hand-built Organization instead of Control Tower | Account Factory, packaged guardrails, a blessed console path | A lab should be cheaper than Control Tower. I want four SCPs I can quote, not fifty I inherited. |
| Same baseline SCP on DEV and PROD | No "DEV is loose" org policy | The account is the blast radius. Loosen IAM inside DEV, not the org ceiling. |
| Region SCP on Workloads only | Shared Services can call regional APIs anywhere | Shared Services needs `us-east-1` for ACM and CloudFront even when workloads live in `sa-east-1`. |
| Trail bucket in the management account (lab) | A compromised management user can delete logs | Moving the bucket to a log-archive account is the production shape. I will not pretend this module already assumes that role. |
| No AWS Config | No managed rule pack, no conformance pack evidence | Config is the line item that makes Control Tower expensive. Add it when you have an auditor, not a portfolio. |
| `for_each` on account aliases | You cannot rename `prod` → `production` without a `moved` block | List index as identity would reshuffle every account ID. |
| Vending off by default | Clone-and-apply does not create four accounts | Account email is a global unique resource. Placeholder mailboxes are refused on apply. |

## How to apply

Review a plan. Do not apply this to an Organization you do not intend to own.

1. Work from the management account. Copy [`terraform.tfvars.example`](terraform.tfvars.example) to `terraform.tfvars` (gitignored).
2. If the org already exists, set `organization_id` and `organization_root_id` from *your* console. Leave the example values in git. Enable trusted access for `cloudtrail.amazonaws.com` if you will create the trail and you did not create the org from this stack.
3. Copy [`backend.tf.example`](backend.tf.example) if this is not a throwaway lab.
4. `terraform init`, `terraform plan -out=tfplan`. Read every account, OU, and policy attachment.
5. Turn on flags one at a time: OUs and SCPs first, then the trail, then `vend_accounts` with **real** mailboxes. `@example.com` fails a precondition.
6. After accounts exist, create the GitHub OIDC roles in Shared Services ([gha-oidc-aws](https://github.com/brunoaquino/gha-oidc-aws)), not in this repo.

Worked variable file: [`examples/lab-org`](examples/lab-org).

Rollback:

- Detach an SCP before deleting it, or Terraform will do that on destroy.
- Destroying `aws_organizations_account` **removes the account from the org** by default; it does not close it unless you set `close_accounts_on_deletion`.
- You cannot un-create an Organization with member accounts still inside. Keep the plan artifact.
- To quarantine: move the account to the Suspended OU. Do not start by closing it.

Import an existing org (IDs are yours; these are shapes, not values):

```bash
terraform import 'aws_organizations_organization.management[0]' o-yourOrgIdHere
```

## What this does not do

- Does not install Control Tower, AFT, or Landing Zone Accelerator.
- Does not build VPCs, Transit Gateway, or DNS. Isolation here is IAM and account, not packets.
- Does not create IAM Identity Center permission sets.
- Does not deploy GuardDuty, Security Hub, Macie, or Config.
- Does not vend accounts until you flip `vend_accounts` and provide real email addresses.
- Does not apply itself. There is no workflow that calls `terraform apply` against an Organization. CI stops at `fmt`, `validate`, and `terraform test`.
- Does not emit cost or incident metrics. There are none to invent.

The next honest repository after this one is the network, then identity. This one stops at "who can do what to which account, and who is watching."

## Assumptions (so a reviewer can falsify them)

- Runtime: Terraform `>= 1.10` (S3 native lockfile in the backend example; native tests). Provider `hashicorp/aws` `>= 5.80, < 7.0`.
- State: local for a disposable lab; S3 + `use_lockfile` for anything you will keep.
- Execution path: laptop or a break-glass role in the management account. Not GitHub Actions apply.
- Criticality: **unsafe to apply blindly**. The default flags keep the dangerous resources off.
- Risk this repo addresses: **blast radius** first, then a **compliance gap** (no org trail, no SCP). It does not address identity churn of workloads inside an account.
