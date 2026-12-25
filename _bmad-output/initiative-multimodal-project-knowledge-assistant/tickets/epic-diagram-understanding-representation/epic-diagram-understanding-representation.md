---
tracker_id: ""
type: epic
title: "Diagram understanding and representation"
parent: "initiative-multimodal-project-knowledge-assistant"
covers: ["CAP-2"]
okrs: ["OKR-2"]
invariants: ["INV-3", "INV-6", "INV-7"]
sources:
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md"
companions:
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md"
after: ["epic-corpus-onboarding-evidence-contract"]
refined: false
risk: high
---

# Diagram understanding and representation

## Description

This epic defines searchable representations for supported diagrams, including visual entities, process structure, labels, relationships, direction, and sequence. It delivers a standalone diagram-enrichment service owning its own FastAPI API boundary in an independently packaged container/image and different Azure Container App from main in both DEV and PROD. The Search Blob indexer Custom Web API skill calls externally reachable HTTPS `POST /v1/enrich` directly. The service requires a Search managed-identity Entra token for the enrichment API audience and allowlists only the Search principal, then uses its own workload identity for vision calls. Neither app communicates with the other; main has no skill route/proxy/client/enrichment URL/permission. It consumes E01's discovered corpus and treats generated descriptions as searchable derivatives, not authoritative evidence.

## Outcome

A developer can find supported diagram concepts and process sequences that are visible only in images, with ambiguity and conflicts preserved for downstream answers.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-2 | Accuracy of labeled diagram entities, processes, and relationships | Unknown | At least 80% | To be set after labeled set creation | To be set after labeled set creation | Evaluation run against the labeled diagram set | — |

## Invariants

- **INV-3 — Derivatives are not authority:** The application shall treat generated diagram descriptions as searchable derivatives.
- **INV-6 — Ambiguity causes restraint:** IF a diagram is unreadable or ambiguous, THEN the assistant shall report the limitation.
- **INV-7 — Conflicts are surfaced:** IF diagram evidence conflicts with text, THEN the assistant shall report the conflict with source identifiers and snapshot version.

## Done when

- The Custom Web API skill calls the service's own FastAPI HTTPS `POST /v1/enrich` directly and receives correlated per-record results for indexing searchable entities, processes, labels, relationships, direction, and sequence.
- The versioned Search skill HTTP request/response contract defines batch record IDs, correlation, source/corpus identity, per-record errors, request/payload/concurrency limits, timeouts, supported compatibility, representation schema/version, and model/configuration version.
- FastAPI authenticates Search identity and audience, rejects anonymous/invalid/wrong-audience/non-allowlisted callers including main identity, and has separately configured externally reachable ingress for managed Search, not an internal-only endpoint behind main.
- Representation provenance retains source diagram and corpus version, enrichment image digest/service version, contract/schema version, model/configuration version, and indexed generation.
- The independent monorepo FastAPI service package has its own Dockerfile/image, development/build/version/deploy/revision/rollback lifecycle, workload identity, probes, readiness, and scaling now; it is not a sidecar or deferred extraction. Packages have no mutual imports, no calls/callbacks/queues between apps, and no mutual readiness probes; enrichment identity cannot access main API.
- Service unavailability affects enrichment/indexing outcomes only; main boot, readiness, and indexed retrieval remain independent.
- Representation quality is measurable against the labeled diagram set.
- Generated representations remain linked to their original diagrams and are not treated as authoritative evidence.
- Unreadable, ambiguous, and conflicting diagram evidence is recorded for downstream handling.

## Boundaries

- Non-goal: Improving diagram coverage beyond the initially supported set.
- Non-goal: Making generated descriptions authoritative evidence.
- Touch point: Corpus onboarding and evidence contract — consumes discovered diagram assets and source identifiers; owner: epic-corpus-onboarding-evidence-contract.

## References

- parent — _bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md, sections Capabilities Matrix, Invariants, Epic map
- architecture spine — _bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md, sections Application and data flows, AD-4, Contract index

## Notes

- Open question: The supported diagram set and extraction approach must be settled against representative diagrams in E04.
- Decision: 2026-12-22 Resolve the separate image-analysis provider conflict by adopting the final architecture spine: the indexer's Custom Web API skill calls the FastAPI route and internal diagram-enrichment module in the single application container.
- Decision: 2026-12-22 Supersede the preceding single-container/internal-module deployment decision with architecture revision 3: a dedicated independently packaged enrichment HTTP service in a different Container App per DEV and PROD, retaining the main skill proxy and adding the authenticated internal `/v1/enrich` contract, independent lifecycle, and versioned representation provenance.
- Decision: 2026-12-22 Architecture revision 4 / AD-11 explicitly supersedes revision 3's main-proxy/internal-service contract above: enrichment owns its FastAPI API boundary and Search calls HTTPS `POST /v1/enrich` directly with its managed identity, enrichment API audience, and Search-only allowlisting. No app communication or mutual imports/API grants/probes; retain independent lifecycle, model configuration, and persisted representation lineage.
