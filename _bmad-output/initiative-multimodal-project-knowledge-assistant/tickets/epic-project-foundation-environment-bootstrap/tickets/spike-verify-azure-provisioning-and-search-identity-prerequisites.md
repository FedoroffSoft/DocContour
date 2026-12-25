---
id: 2
type: spike
title: "Verify Azure provisioning and Search identity prerequisites"
parent: epic-project-foundation-environment-bootstrap
covers: []
context: ["_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md"]
after: []
refined: false
hitl: true
risk: medium
---

# Verify Azure provisioning and Search identity prerequisites

## Description

Engineering owns the preflight for the acquired Azure subscription. The DEV and PROD rollout stories need a verified deployment target, an estimate for each environment, and an implementable Search identity binding.

## Approach

1. Ask the owner to confirm the subscription, tenant, candidate region, and repository coordinate for DEV federation.
2. Verify service availability, quotas, identity-registration permissions, role-assignment permissions, and applicable provider requirements.
3. Compare supported Search SKUs, monitoring caps, and costs separately for DEV and PROD.
4. Verify the supported Search managed-identity token flow for each enrichment API audience.
5. Verify how Container Apps can pull from GHCR while publication is gated.

## Acceptance Criteria

1. **Target verified.** Record the target IDs, region, supported services, quotas, and which operator can create identities and assignments. Document specific gaps if the target is unworkable.
2. **Cost decision ready.** Deliver separate DEV and PROD estimates, tier and cap recommendations, and proposed alert recipients. Account for the single Free Search service constraint. This investigation can finish before spend approval; the owner approves each environment separately before its billable apply.
3. **Identity design ready.** Record the proposed Entra registration, `authResourceId` and token audience, the environment's Search principal, the exact DEV OIDC repository/environment subject, and which identity provisions each. List the authorization and negative checks the rollout will run before enabling ingress. Record a supported private GHCR pull method and where any required secret is kept, or report a concrete registry blocker.
4. **Outcome recorded.** Add dated findings and owner decisions to the [E00 handoff](../epic-project-foundation-environment-bootstrap.md#epic-inception-handoff). An unsupported or unapproved option must have a reason and a named decision owner.

Verify: A reviewer can identify the exact target, cost proposal, and identity configuration without inferring any value. Use read-only checks in this investigation; live end-to-end authorization is verified during rollout.

## References

- parent — [E00 handoff](../epic-project-foundation-environment-bootstrap.md#epic-inception-handoff)
- architecture — [HTTP seam and security](../../../arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md#http-seam-and-security)

## Notes

- Risk: an unsupported Search/region/identity combination forces rework or billable changes.
