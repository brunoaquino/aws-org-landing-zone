# ADR 002 — Hand-built Organization for the lab, not Control Tower

## Status

Accepted.

## Context

Control Tower is the default answer to "we need a landing zone." It also turns on AWS Config in every enrolled account and region, plus a set of mandatory guardrails the account team did not write. For a portfolio lab, or a first Organization, that is the expensive way to buy blast-radius isolation.

The isolation I actually need is: DEV cannot use PROD IAM, the trail cannot be silenced from a member account, and a burned account has a place to go.

## Decision

Build the Organization with Terraform: OUs, four member accounts, minimal SCPs, one organization CloudTrail (management events). Skip Control Tower, AFT, and Landing Zone Accelerator until there is an auditor or a fleet that justifies Config everywhere.

## Consequences

- No Account Factory UI. Vending is `aws_organizations_account` and an email that must be unique in AWS.
- No packaged detective guardrails. Public S3 and open SSH are out of scope here.
- The OU layout still maps if Control Tower arrives later. This is a floor, not a protest.
- The bill is the trail bucket and whatever people leave running in DEV. It is not a Config recorder in `eu-central-1` for an account that has never left `sa-east-1`.
