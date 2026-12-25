---
id: 5
type: story
title: "Promote and roll back one app in PROD"
parent: epic-project-foundation-environment-bootstrap
covers: ["E00-REQ-03", "E00-REQ-04", "E00-REQ-05", "E00-REQ-06", "E00-REQ-07", "E00-REQ-08", "E00-REQ-09", "E00-REQ-11", "E00-REQ-12", "E00-REQ-13", "E00-REQ-14", "E00-REQ-17", "E00-REQ-18", "E00-REQ-19"]
okrs: ["OKR-7"]
invariants: ["INV-9", "INV-10", "INV-11", "INV-14", "INV-15"]
context: ["_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md"]
after: [3, 4]
refined: true
hitl: true
risk: medium
---

# Promote and roll back one app in PROD

## Description

The owner authorizes PROD spending and approves promotion of a DEV-tested digest through the verified GitHub protection path. The operator can restore the selected app's accepted revision independently.

## Requirements

- **E00-REQ-03 — Isolated PROD:** Bicep shall provision the PROD baseline with separate configuration, identities, data, and monitoring in the same subscription as DEV.
- **E00-REQ-03 — Two PROD apps:** Each PROD Container App shall have separate ingress, workload identity, probes, revisions, and scaling.
- **E00-REQ-04 — PROD-only identity:** The protected `prod` workflow shall authenticate through a PROD-only federated identity scoped to the existing repository.
- **E00-REQ-04 — Fixed release target:** Each PROD app release job shall reject a deployment target other than its designated Container App.
- **E00-REQ-05 — PROD identity binding:** The PROD IaC shall provision the enrichment API registration, token audience, and Search-only permission before enabling external skill ingress.
- **E00-REQ-05 — PROD Search only:** The PROD enrichment scaffold shall accept skill calls only from the PROD Search principal with the PROD enrichment API audience.
- **E00-REQ-06 — Peer independence:** The promoted app's availability shall remain independent of the peer app's readiness.
- **E00-REQ-07 — PROD what-if:** The PROD provisioning workflow shall capture Bicep what-if before applying the PROD parameter set.
- **E00-REQ-08 — Cost controls:** The PROD rollout shall configure approved alerts, recipients, and telemetry caps before enabling model calls.
- **E00-REQ-09 — PROD telemetry:** The PROD environment shall route redacted app telemetry and supported service diagnostics to their respective PROD destinations.
- **E00-REQ-11 — Audited approval:** The protected workflow shall record explicit approval by the designated solo owner.
- **E00-REQ-11 — Same artifact:** WHEN the selected app is approved, the workflow shall deploy its DEV-tested digest without rebuilding.
- **E00-REQ-12 — Restore accepted revision:** WHEN rollback is approved, the workflow shall restore the selected app's compatible accepted revision without changing the peer's revision.
- **E00-REQ-12 — Per-app serialization:** The workflow shall serialize promotions and rollbacks for the same app and environment.
- **E00-REQ-13 (OKR-7) — Release inventory:** The workflow shall record both app versions and digests, corpus version, indexed generation, AI configuration, approval, and test evidence.
- **E00-REQ-14 — Compatibility gates:** The PROD workflow shall check the skill authentication and schema separately from persisted-index compatibility for promotion and rollback.
- **E00-REQ-17 — Operator runbook:** The repository shall document PROD promotion, rollback, protection rules, cost controls, and cleanup.
- **E00-REQ-18 — Denied API access:** Each PROD API shall reject tokens presented by the other app's workload identity.
- **E00-REQ-19 — Refused promotion:** IF any required release gate fails, THEN the promotion workflow shall leave the accepted PROD revision unchanged.

## Invariants & Boundaries

- `INV-9` — Foundry infrastructure; `INV-10` — environment separation; `INV-11` — protected secrets; `INV-14` — protected promotion; `INV-15` — release provenance.
- Use scaffold/fixture smoke checks, including tests against environment-specific bindings. Corpus clearance independently gates public publication. E04/E05 own later product evidence and mature release gates.

## Verification

| Case | Input | Expected result | Check |
|---|---|---|---|
| PROD settings | Approved PROD settings | What-if passes; workload identities, ingress, monitoring and release targets are isolated from DEV | Inspect CI logs and Azure resource inventory |
| Cost and telemetry | Approved spend and selected Search tier | Tier fits the available corpus evidence; alerts, recipients and caps are configured; app and resource telemetry target their PROD destinations | Recheck tier and feature support before promotion; inspect Azure settings |
| Authorization | PROD Search identity, then DEV Search, wrong audience, anonymous and peer identities | IaC establishes registration, audience, and Search-only grant before ingress. Only PROD Search reaches the stub; neither app can invoke the peer API | Check deployment evidence and run direct skill smoke checks |
| Structural isolation | Inspect effective PROD configuration and submit a peer target to the release job | No peer route, client, URL, credential, grant, callback, queue, import, or readiness probe; the job refuses the peer target | Inspect configuration and check the refused job |
| Protected success | Solo-owner approval for one DEV-tested digest while publication is gated | PROD pulls the exact digest from private GHCR without rebuilding; anonymous pulls fail; the peer revision stays unchanged | Compare registry, workflow and revision records |
| Inventory | Inspect promotion and rollback evidence | Both versions and digests, fixture/corpus version, indexed generation, AI configuration, check results, and approver recorded; inapplicable values explicitly marked | Reconcile CI, Azure revision and approval records |
| Refused promotion | No approval, mismatched DEV digest, failed preflight, incompatible fixture, or failing required smoke check | Accepted PROD revision and traffic stay unchanged | Exercise each gate and compare accepted revisions before and after |
| Independent rollback | Select a previously accepted compatible revision | Only the target app restores its revision, with current authorization still enforced | Compare rollback log and both revisions |
| Concurrent release | Overlap a promotion and rollback for one app | Operations for that app serialize; no competing revision changes | Inspect workflow concurrency evidence |

Verify: Perform one authorized promotion and rollback using fixture evidence, then confirm a refused promotion leaves both PROD revisions unchanged.

## References

- parent — [E00 requirements](../epic-project-foundation-environment-bootstrap.md#requirements)
- prerequisite — [GitHub approval investigation](spike-verify-protected-github-promotion-for-a-solo-owner.md)
- prerequisite — [DEV release evidence](story-deploy-one-tested-app-to-dev.md)
- architecture — [Independent app release and rollback](../../../arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md#independent-app-release-and-rollback)

## Notes

- Risk: a misbound promotion workflow could bypass approval or deploy a different artifact.
