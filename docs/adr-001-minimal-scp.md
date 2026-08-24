# ADR 001 — Minimal SCPs, attached to OUs, not the root

## Status

Accepted.

## Context

A landing zone that ships forty service control policies is indistinguishable from Control Tower, except nobody on the team can explain a Deny during an incident. A landing zone with zero SCPs is an Organization in name only.

I needed a ceiling that is small enough to quote from memory and large enough that a member account cannot walk away from the audit trail.

## Decision

Ship four working Denies plus a quarantine Deny-all:

1. `organizations:LeaveOrganization`
2. CloudTrail stop / delete / empty selectors (`UpdateTrail` stays allowed)
3. Account root user
4. Regional APIs outside `allowed_regions` (Workloads OU only)
5. Deny-all on the Suspended OU

Attach them to OUs. Never to the organization root.

## Consequences

- The management account is still a single point of failure. That is documented, not accidental.
- Most "governance" requests (tags, encryption, public S3, instance families) are rejected at this layer and sent to Config, OPA, or IAM.
- Repairing a trail does not require detaching an SCP. Silencing a trail still does.
