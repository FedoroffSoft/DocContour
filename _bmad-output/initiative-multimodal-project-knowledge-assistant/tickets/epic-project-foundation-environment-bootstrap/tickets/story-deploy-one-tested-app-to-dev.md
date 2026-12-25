---
id: 4
type: story
title: "Deploy one tested app to DEV"
parent: epic-project-foundation-environment-bootstrap
covers: ["E00-REQ-03", "E00-REQ-04", "E00-REQ-05", "E00-REQ-06", "E00-REQ-07", "E00-REQ-08", "E00-REQ-09", "E00-REQ-10", "E00-REQ-13", "E00-REQ-14", "E00-REQ-17", "E00-REQ-18"]
okrs: ["OKR-7"]
invariants: ["INV-9", "INV-10", "INV-11", "INV-12", "INV-13", "INV-15"]
context: ["_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md"]
after: [1, 2]
refined: true
hitl: true
risk: medium
---

# Deploy one tested app to DEV

## Description

The owner authorizes DEV spending using the preflight findings. A merge of a validated app change deploys that app through OIDC and records its tested digest for PROD.

## Requirements

- **E00-REQ-03 — DEV resources:** Bicep shall provision the named DEV resource group and the environment resources in the epic's technology baseline.
- **E00-REQ-03 — App independence:** Each DEV app shall have one Consumption image with separate ingress, workload identity, probes, scaling, and revisions.
- **E00-REQ-04 — Scoped CI identity:** GitHub's `dev` workflow shall authenticate through the DEV-only identity bound to the exact repository and environment.
- **E00-REQ-05 — DEV identity binding:** The DEV IaC shall provision the enrichment API registration, token audience, and Search-only permission before enabling external skill ingress.
- **E00-REQ-05 — Direct Search access:** The enrichment scaffold shall require a valid enrichment-audience token from the DEV Search principal on HTTPS `POST /v1/enrich`.
- **E00-REQ-06 — Main readiness:** WHILE enrichment is stopped, main shall pass its independent health and persisted-index fixture checks.
- **E00-REQ-07 — What-if gate:** The DEV apply workflow shall capture Bicep what-if before applying the DEV parameter set.
- **E00-REQ-08 — Cost controls:** The DEV rollout shall configure approved alerts, recipients, and telemetry caps before enabling model calls.
- **E00-REQ-09 — DEV telemetry:** The DEV environment shall send redacted app telemetry and supported service diagnostics to their respective DEV destinations.
- **E00-REQ-10 — Image provenance:** GitHub Actions shall publish each tested app image to a private GHCR package with an immutable commit-SHA tag.
- **E00-REQ-10 — Per-app deploy:** WHEN a validated app change merges to `main`, the DEV workflow shall deploy only that app's tested digest.
- **E00-REQ-13 (OKR-7) — DEV evidence:** The workflow shall record both app versions and digests, fixture or corpus version, AI configuration, indexed-generation status, and release evidence.
- **E00-REQ-14 — Compatibility evidence:** The DEV workflow shall verify the direct skill envelope separately from the persisted-index fixture consumed by main.
- **E00-REQ-17 — Runbook:** The DEV runbook shall record prerequisites, deploy steps, cost controls, and cleanup.
- **E00-REQ-18 — Denied API access:** Each DEV API shall reject tokens presented by the other app's workload identity.

## Invariants & Boundaries

- `INV-9` — Foundry infrastructure; `INV-10` — environment separation; `INV-11` — protected secrets; `INV-12` — pipeline validation; `INV-13` — DEV deployment; `INV-15` — release provenance.
- Extend the runnable Bicep seed from the local validation story. Use a no-inference skill stub and persisted-index fixture. Product skill logic, indexing, and retrieval implementation remain in later epics.

## Verification

| Case | Input | Expected result | Check |
|---|---|---|---|
| Preflight and apply | Approved DEV settings | Bicep lint, build and what-if pass; resource inventory matches DEV parameters | Inspect CI logs and Azure resource inventory |
| Identity and skill | DEV Search call, then no token and wrong principal/audience | IaC establishes the API registration, audience, and Search-only grant before ingress. Only DEV Search receives a fixture response; cross-app access is denied | Inspect IaC deployment evidence and run scaffold smoke checks |
| Independent operation | Stop one app at a time | Main health and persisted-index fixture checks pass with enrichment stopped; Search reaches enrichment with main stopped | Inspect health and smoke results |
| Structural isolation | App source and effective DEV permissions/configuration | No peer route, client, URL, credential, grant, callback, queue, import, or readiness probe | Check boundary test results and inspect Azure configuration |
| Release | Merge a one-app change before public clearance | Scoped OIDC uses no long-lived Azure credential; authorized DEV pulls the private GHCR digest; anonymous pulls fail; peer revision is unchanged | Compare registry, workflow and revision records |
| Inventory | Inspect recorded deployment evidence | Both versions and digests, fixture/corpus version, indexed generation, AI configuration, and smoke results are present; inapplicable values are explicitly marked | Reconcile inventory against CI and Azure revisions |
| Monitoring | Make a fixture request to each app | Distinct app telemetry reaches DEV Application Insights; Search and supported model diagnostic settings target the DEV workspace; alerts and caps are configured | Inspect diagnostic settings and sample telemetry |

Verify: Complete one merge-to-DEV run, reconcile its deployed digest with the release inventory, and observe direct Search authorization without invoking a model.

## References

- parent — [E00 requirements](../epic-project-foundation-environment-bootstrap.md#requirements)
- prerequisite — [Azure preflight](spike-verify-azure-provisioning-and-search-identity-prerequisites.md)
- architecture — [Operational envelope](../../../arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md#operational-envelope)

## Notes

- Risk: a wrong DEV scope or identity could deploy outside the approved boundary.
