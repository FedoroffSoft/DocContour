---
tracker_id: ""
type: epic
title: "Evaluation and quality gates"
parent: "initiative-multimodal-project-knowledge-assistant"
covers: ["CAP-5"]
okrs: ["OKR-2", "OKR-3", "OKR-4", "OKR-6"]
invariants: ["INV-3", "INV-6", "INV-7"]
sources:
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md"
companions:
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md"
after: ["epic-corpus-onboarding-evidence-contract", "epic-diagram-understanding-representation", "epic-multimodal-grounded-assistant"]
refined: false
risk: high
---

# Evaluation and quality gates

## Description

This epic creates the labeled diagram and question set and measures extraction, retrieval, correctness, and unsupported claims. Claim-status and citation-coverage evaluation are deferred to a later project phase. It consumes the implemented corpus, diagram, and assistant capabilities before release promotion.

## Outcome

The team can run repeatable quality gates against approximately 10–20 diagrams and 20–30 representative questions before declaring implementation complete.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-2 | Accuracy of labeled diagram entities, processes, and relationships | Unknown | At least 80% | To be set after labeled set creation | To be set after labeled set creation | Evaluation run against the labeled diagram set | — |
| OKR-3 | Required supporting evidence retrieved | Unknown | At least 90% | To be set after evaluation set creation | To be set after evaluation set creation | Evaluation cases with required evidence labels | — |
| OKR-4 | Evaluated answer correctness | Unknown | At least 80% | To be set after evaluation set creation | To be set after evaluation set creation | Labeled question-and-answer evaluation set | — |
| OKR-6 | Critical unsupported claims in the acceptance set | Unknown | 0 | 0 | 0 | Red-team and acceptance evaluation results | — |

## Invariants

- **INV-3 — Derivatives are not authority:** The evaluation shall distinguish generated derivatives from authoritative evidence.
- **INV-6 — Ambiguity causes restraint:** The evaluation shall include unreadable or ambiguous evidence cases.
- **INV-7 — Conflicts are surfaced:** The evaluation shall include conflicting diagram and text evidence cases.

## Done when

- The initial labeled set contains approximately 10–20 diagrams and 20–30 representative questions.
- Extraction, retrieval, correctness, and unsupported-claim results are reported.
- Initial release floors are evaluated: 80% extraction, 90% evidence retrieval, 80% answer correctness, and zero critical unsupported claims. Citation coverage and visible claim-status labels are not current-release gates.
- Abstention quality and unresolved-link counter-metrics are reviewed.
- Integration tests exercise direct Search → enrichment's own FastAPI HTTPS `POST /v1/enrich`: Search managed-identity token, enrichment API audience, Search-only principal allowlisting, record/correlation propagation, batch/schema/limits, partial failures, and timeouts. Anonymous, invalid/wrong-audience tokens, and non-Search principals including main identity are rejected.
- Evaluation evidence records both image digests/versions as provenance, Search skill/schema compatibility, produced-index-schema-to-main retrieval compatibility, corpus, persisted indexed generation, enrichment/model configuration lineage, and the representations actually evaluated; no peer HTTP compatibility tests.
- Failure-isolation tests show that unavailable, failing, or slow enrichment does not prevent main boot/readiness or indexed retrieval/answers; each app's own probes, readiness, and scaling are verified independently.
- Negative architecture/configuration/trace tests prove no app calls in either direction, callbacks, queues, mutual imports, or mutual readiness probes; main contains no skill route/proxy/client/enrichment URL/permission. Identity tests deny main access to enrichment and enrichment access to main API.
- Per-app promotion/rollback tests validate independent ingress, probes, readiness, scaling, and rollouts against the Search skill or persisted index schema each app owns, without paired deployment or regenerating representations for every app release.

## Boundaries

- Non-goal: Setting Good and Excellent bands before the evaluation corpus establishes a baseline.
- Non-goal: Replacing the product implementation with a test-only prototype.
- Touch point: Multimodal grounded assistant — consumes synthesized answer and retrieval behavior; owner: epic-multimodal-grounded-assistant.

## References

- parent — _bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md, sections OKRs, Invariants, Epic map
- architecture spine — _bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md, sections AD-7, Contract index, Capability map

## Notes

- Open question: Good and Excellent evaluation bands remain provisional until the labeled set exists.
- Decision: 2026-12-22 Add two-app integration, evaluation/indexed-generation lineage, independent lifecycle compatibility, and enrichment failure-isolation gates without changing quality floors or deferred claim/citation scope.
- Decision: 2026-12-22 Architecture revision 4 / AD-11 supersedes revision 3's two-hop/proxy/peer HTTP gates. Test direct Search-to-enrichment skill/schema/auth, produced index schema consumed by main, no communication and denied mutual API identity access, persisted generation lineage, and independent lifecycles; preserve all quality floors and deferred claims/citations.
