---
tracker_id: ""
type: epic
title: "Multimodal grounded assistant"
parent: "initiative-multimodal-project-knowledge-assistant"
covers: ["CAP-3", "CAP-4"]
okrs: ["OKR-3", "OKR-4", "OKR-6"]
invariants: ["INV-3", "INV-6", "INV-7", "INV-8"]
sources:
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md"
companions:
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md"
after: ["epic-corpus-onboarding-evidence-contract", "epic-diagram-understanding-representation"]
refined: false
risk: high
---

# Multimodal grounded assistant

## Description

This epic calls Foundry IQ knowledge-base retrieval to plan queries, retrieve linked HTML, original diagrams, generated representations, relationships, and step evidence, and synthesize grounded answers. Main owns UI/FastAPI/retrieval only and reads persisted indexed derivatives, not enrichment's API. It contains no skill route, proxy, enrichment client/URL/permission, or live app-to-app integration in either direction. No calls, callbacks, queues, mutual package imports, or mutual readiness probes connect the apps; neither app identity can access the other API. Main boot/readiness are independent. Claim-status labels and claim-level citations are deferred to a later project phase.

## Outcome

Analysts and developers receive synthesized answers based on retrieved snapshot evidence, with conflicts and insufficient evidence clearly reported.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-3 | Required supporting evidence retrieved | Unknown | At least 90% | To be set after evaluation set creation | To be set after evaluation set creation | Evaluation cases with required evidence labels | — |
| OKR-4 | Evaluated answer correctness | Unknown | At least 80% | To be set after evaluation set creation | To be set after evaluation set creation | Labeled question-and-answer evaluation set | — |
| OKR-6 | Critical unsupported claims in the acceptance set | Unknown | 0 | 0 | 0 | Red-team and acceptance evaluation results | — |

## Invariants

- **INV-6 — Ambiguity causes restraint:** IF evidence is unreadable, ambiguous, or insufficient, THEN the assistant shall abstain from inventing a sequence.
- **INV-7 — Conflicts are surfaced:** IF diagram evidence conflicts with text, THEN the assistant shall report the conflict.
- **INV-8 — Snapshot boundary holds:** The application shall answer only from the supplied versioned snapshot.

## Done when

- Analysts can ask entity questions and receive linked multimodal evidence.
- Developers can trace processes using diagram sequence and detailed step evidence.
- Foundry IQ synthesis is called through the Python `KnowledgeBaseRetrievalClient`, and the response is mapped to the application contract.
- Every retrieval request is restricted to the selected Corpus Snapshot.
- Conflicting, ambiguous, or insufficient evidence produces restraint rather than invented process sequences.
- Main boot, readiness, and indexed-only retrieval/answer behavior remain available when enrichment is unavailable or times out; query requests do not invoke `/v1/enrich`.
- Retrieval selects a compatible indexed generation and retains its corpus/representation lineage independently of the currently deployed enrichment image.
- Compatibility tests cover the produced index schema consumed through Foundry IQ, not a peer HTTP contract. The retained shared index is evidence flow, not live communication between Container Apps.

## Boundaries

- Non-goal: Automatic document authoring or process modification.
- Non-goal: Answering from a live or synchronized external corpus.
- Touch point: Diagram understanding and representation — consumes searchable diagram representations; owner: epic-diagram-understanding-representation.
- Touch point: Corpus onboarding and evidence contract — consumes version and source boundaries; owner: epic-corpus-onboarding-evidence-contract.

## References

- parent — _bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md, sections Journeys, Capabilities Matrix, Invariants, Epic map
- architecture spine — _bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md, sections AI and probabilistic boundaries, AD-5, Capability map

## Notes

- Open question: The user access model must be settled before exposing the assistant beyond the portfolio demo.
- Decision: 2026-12-22 Consume enrichment through indexed representations only; the independently deployed enrichment service is not a live query, main boot, or readiness dependency.
- Decision: 2026-12-22 Architecture revision 4 / AD-11 supersedes revision 3's main-proxy decision: main is query-only, with no skill route/proxy/client/enrichment URL/permission and no app communication in either direction. Search directly calls enrichment's own FastAPI boundary; main consumes compatible persisted indexed evidence via Foundry IQ only.
