---
id: 3
type: spike
title: "Verify protected GitHub promotion for a solo owner"
parent: epic-project-foundation-environment-bootstrap
covers: []
after: []
refined: false
hitl: true
risk: medium
---

# Verify protected GitHub promotion for a solo owner

## Description

Engineering owns the GitHub protection investigation. The PROD release story needs a supported approval mechanism that identifies the solo owner and produces an audit record.

## Approach

1. Confirm the personal `owner/repo`, current plan and visibility, and intended approver with the repository owner.
2. Check branch protection, required checks, environment restrictions, and audit evidence on the existing repository.
3. Demonstrate the approval path with a harmless workflow or document the exact configuration gap and supported options.

## Acceptance Criteria

1. **Repository and approver confirmed.** Record the repo coordinate, current visibility and plan, the designated approver, and the intended `prod` federation subject.
2. **Approval mechanism verified.** Show an auditable approval event that allows the solo owner to approve while refusing deployment without approval. Use settings evidence and a no-op workflow where available.
3. **Decision recorded.** Record the supported configuration in the [E00 handoff](../epic-project-foundation-environment-bootstrap.md#epic-inception-handoff). If current settings cannot support it, present the specific plan or configuration options to the owner; leave PROD gated pending a compliant choice.
4. **Branch-protection finding available independently.** Record whether required PR checks can be enforced on the existing repo as soon as verified. Pass this result to the local validation story without waiting for the PROD approval finding.

Verify: The handoff links the test or authoritative settings evidence and identifies the account that can approve. No public visibility change is part of this investigation.

## References

- parent — [E00 handoff](../epic-project-foundation-environment-bootstrap.md#epic-inception-handoff)

## Notes

- Risk: an unsupported configuration would leave a release unprotected or leave the solo owner unable to approve it.
