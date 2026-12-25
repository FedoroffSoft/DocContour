---
tracker_id: ""
type: epic
title: "Foundry delivery and release operations"
parent: "initiative-multimodal-project-knowledge-assistant"
covers: ["CAP-6"]
okrs: ["OKR-7"]
invariants: ["INV-9", "INV-10", "INV-11", "INV-12", "INV-13", "INV-14", "INV-15"]
sources:
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md"
companions:
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md"
after: ["epic-project-foundation-environment-bootstrap", "epic-evaluation-quality-gates"]
refined: false
risk: high
---

# Foundry delivery and release operations

## Description

This epic establishes Azure AI Foundry usage, separate Dev and Prod environments, configuration-as-code, protected secrets, independent per-app GitHub CI/CD, rollout, promotion, rollback, smoke validation, and release provenance. Each environment has two different Azure Container Apps with independently packaged main and enrichment images, development/build/version/deploy/revision/rollback/scaling lifecycles, probes, and readiness now. It consumes evaluation results and release-gate evidence from E04.

## Outcome

A release operator can identify the corpus, both image digests and versions, Search skill/index schema versions, indexed generation, and AI configuration used by a tested deployment, and independently promote or roll back either app through protected Dev-to-Prod controls. Compatibility concerns direct Search-to-enrichment skill/schema/auth and persisted-index-schema-to-main retrieval, never a peer HTTP contract.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-7 | Releases recording corpus, application, and relevant AI configuration versions | None established | Every release records all three versions | Tested artifact and evaluation result retained | Same tested artifact promoted without rebuild where practical | Release provenance record and CI/CD records | — |

## Invariants

- **INV-9 — Foundry is core infrastructure:** The application shall use Foundry IQ for knowledge-base retrieval and synthesis, and Microsoft Foundry for model configuration and evaluation workflow.
- **INV-10 — Environments remain separate:** The delivery system shall keep Dev and Prod environments separate.
- **INV-11 — Secrets remain protected:** The project shall exclude secrets from Git.
- **INV-12 — Pipeline validation:** The delivery system shall build and test through GitHub CI/CD.
- **INV-13 — Dev deployment:** The delivery system shall deploy merges to Dev.
- **INV-14 — Production promotion:** The delivery system shall protect and audit Production promotion.
- **INV-15 — Release provenance is retained:** The release process shall record corpus, application, and relevant AI configuration versions.

## Done when

- Azure AI Foundry usage and relevant configuration are documented and versioned.
- Pull requests run automated validation and merges deploy affected apps to Dev through independent workflows; the unchanged other app need not deploy.
- Production promotion is protected, approved, and auditable.
- Smoke validation and release inventory record both image digests/versions as provenance, Search skill/schema and produced index schema compatibility, corpus, indexed generation, relevant AI configuration, evaluation evidence, and per-app revisions.
- Each app's tested image is promoted without rebuild where practical. Recording both digests in inventory does not require paired deployment.
- Independent rollout, promotion, revision selection, rollback, and scaling are documented and validated for each app against its own Search skill or persisted index schema contract, with protected approvals and separate direct-ingress smoke checks; no peer HTTP compatibility tests.
- Main boot/readiness and indexed retrieval survive enrichment rollout, rollback, timeout, or outage; enrichment has its own probes/readiness and vision workload identity.
- Smoke tests call main's own ingress for UI/API/retrieval and enrichment's own externally reachable FastAPI HTTPS `POST /v1/enrich` directly as Search with its managed-identity token for the enrichment API audience. Enrichment rejects anonymous/wrong-audience/non-Search callers; main identity is denied enrichment API access, and enrichment identity is denied main API access.
- Deployment configuration has no main skill route/proxy/client/enrichment URL/permission, no app-to-app calls/callbacks/queues, no mutual package imports or readiness probes. Separate ingress is retained even if the apps share a Container Apps environment per DEV/PROD. Persisted indexed evidence via Foundry IQ is the only retained evidence flow.

## Boundaries

- Non-goal: Operating the external Confluence export or synchronization pipeline.
- Non-goal: Combining Dev and Prod into one environment.
- Touch point: Evaluation and quality gates — consumes evaluation results and release-gate evidence; owner: epic-evaluation-quality-gates.
- Touch point: Azure AI Foundry — supplies model configuration and evaluation workflow; Foundry IQ supplies managed query planning, retrieval, and synthesis without an application-controlled agent loop.

## References

- parent — _bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md, sections OKRs, Invariants, Epic map, Release gates
- architecture spine — _bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md, sections AD-2, AD-3, AD-7, AD-8, Capability map

## Notes

- Open question: Named approval ownership for Dev validation and Production promotion must be settled before CI/CD implementation.
- Decision: 2026-12-22 Adopt independent main/enrichment rollout, promotion, rollback, revisions, and scaling now. Compatibility release inventory records both digests and indexed lineage but never forces paired deployment; per-app operations validate the compatible peer and indexed generation.
- Decision: 2026-12-22 Architecture revision 4 / AD-11 supersedes revision 3's proxy/app-to-app and compatible-peer HTTP requirements above. Operate separate direct ingress with Search calling enrichment's own FastAPI API, no app communication or mutual API access, independent rollouts/probes/scaling, and persisted-index-schema retrieval compatibility. Both digests remain provenance only, with no paired-release requirement.
