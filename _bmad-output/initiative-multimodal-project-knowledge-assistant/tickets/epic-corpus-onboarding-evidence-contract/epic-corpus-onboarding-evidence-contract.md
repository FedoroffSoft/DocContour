---
tracker_id: ""
type: epic
title: "Corpus onboarding and evidence contract"
parent: "initiative-multimodal-project-knowledge-assistant"
covers: ["CAP-1"]
okrs: ["OKR-1", "OKR-7"]
invariants: ["INV-1", "INV-2", "INV-8"]
sources:
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md"
companions:
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md"
after: ["epic-project-foundation-environment-bootstrap"]
refined: false
risk: medium
---

# Corpus onboarding and evidence contract

## Description

This epic uses a Foundry IQ Blob indexer and skillset to discover and index one versioned documentation snapshot, resolve available references, and record transparent indexing diagnostics. E01 configures the Custom Web API skill URI directly to E02's own FastAPI boundary at externally reachable HTTPS `POST /v1/enrich`, with the enrichment API audience and Search managed identity; only the Search principal is allowlisted. Main is not in this authenticated skill path and has no skill route/proxy/client/enrichment URL/permission. Blob Storage is an externally populated input; this epic does not upload, publish, organize, or manage the lifecycle of stored files. It provides E02 and E03 with trustworthy source material without requiring the external Confluence export or synchronization pipeline.

## Outcome

A release operator can see the indexing outcome for every supplied HTML and image file, including unresolved HTML references, while indexing continues for usable files.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Supplied HTML and image files with a recorded processing outcome | Unknown | Every supplied file has a processing outcome; broken HTML links do not fail ingestion | To be set after corpus inspection | To be set after corpus inspection | Ingestion report and release artifact | — |
| OKR-7 | Releases recording corpus, application, and relevant AI configuration versions | None established | Every release records all three versions | Tested artifact and evaluation result retained | Same tested artifact promoted without rebuild where practical | Release provenance record and CI/CD records | — |

## Invariants

- **INV-1 — Discover before indexing:** The ingestion service shall discover supplied HTML and image files before indexing.
- **INV-2 — Broken links are non-blocking:** IF an HTML reference does not resolve to a supplied file, THEN the ingestion service shall record it and continue processing.
- **INV-8 — Snapshot boundary holds:** The application shall answer only from the supplied versioned snapshot.

## Done when

- Every supplied HTML and image file has a recorded processing outcome.
- Unresolved HTML references identify their source page and referenced target without failing the snapshot.
- The indexed source material is traceable to its corpus version.
- The ingestion output is usable by the diagram and retrieval epics.
- The skill URI and audience target enrichment directly; Search managed-identity authentication succeeds, while missing/invalid tokens, wrong audience, and every non-allowlisted principal (including main identity) are rejected.
- Batched record IDs, request/trace correlation, source identifiers, contract version, per-record results/errors, and indexing outcomes survive the direct Search-to-enrichment HTTP boundary, including timeout and partial-failure paths.
- Indexed-generation provenance links the corpus, enrichment image/contract/model configuration, and representations without making main boot/readiness or query retrieval depend on enrichment.
- The produced index schema is compatible with main retrieval through Foundry IQ; this persisted evidence flow requires no app-to-app calls, callbacks, queues, or peer HTTP contract.

## Boundaries

- Non-goal: Building the external Confluence export or synchronization pipeline.
- Non-goal: Supporting multiple unrelated project corpora in the initial release.
- Touch point: Versioned documentation bundle — supplies HTML, images, metadata, source version, and license.

## References

- parent — _bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md, sections Capabilities Matrix, Invariants, Epic map
- architecture spine — _bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md, sections AD-4, AD-5, AD-6, AD-8, Contract index

## Notes

- Open question: The corpus version identification and retention policy must be settled before the first release.
- Decision: 2026-12-22 Retain the Search-authenticated main skill proxy and integrate the separate enrichment Container App over internal HTTPS with managed-identity Entra audience authentication, main-principal allowlisting, and end-to-end record correlation.
- Decision: 2026-12-22 Architecture revision 4 / AD-11 explicitly supersedes the revision 3 proxy/internal-HTTPS/main-principal decision above. E01 targets enrichment's own FastAPI HTTPS `POST /v1/enrich` directly with the Search managed identity and enrichment API audience; only Search is allowlisted. Main has no skill integration, and the apps never communicate; persisted indexed evidence and generation lineage remain.
