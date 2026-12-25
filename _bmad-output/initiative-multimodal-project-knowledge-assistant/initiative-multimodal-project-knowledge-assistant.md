---
title: "Multimodal Project Knowledge Assistant"
type: initiative
template: prd
label: "Initiative PRD"
version: 1.6.0
description: "Outcomes, guardrails and the epic map for a multimodal project knowledge assistant."
created: "2026-12-21"
updated: "2026-12-22"
view: offer
mode: freeform
sources:
  - ../elicitation-multimodal-project-knowledge-assistant/target.md
  - ../elicitation-multimodal-project-knowledge-assistant/elicitation-multimodal-project-knowledge-assistant.md
companions:
  - arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md
---

# Multimodal Project Knowledge Assistant

## Table of Contents

- [Problem and users](#problem-and-users)
- [Journeys](#journeys)
- [Scope and non-goals](#scope-and-non-goals)
- [OKRs](#okrs)
- [Invariants](#invariants)
- [Shared nouns and seams](#shared-nouns-and-seams)
- [Capabilities Matrix](#capabilities-matrix)
- [Epic map](#epic-map)
- [Deferred decisions and risks](#deferred-decisions-and-risks)
- [References](#references)

## Problem and users

Analysts and developers need reliable answers about entities, processes, steps, and relationships in a fixed snapshot of a software project's Confluence documentation. Important evidence exists in both HTML pages and technical diagrams. Text-only search cannot reliably find or explain concepts that appear only visually.

The initiative builds a portfolio application on Azure AI Foundry. It validates a versioned documentation bundle, represents supported diagrams for search, retrieves linked evidence across modalities, and answers questions while handling ambiguity and insufficient evidence. Claim-status labels and claim-level citations are deferred to a later project phase. The external Confluence export and synchronization pipeline are not part of this initiative.

The primary users are:

- **Analysts:** investigate project concepts, relationships, and process behavior.
- **Developers:** understand implementation-relevant entities, process steps, and diagrams.

Release and corpus operators are supporting actors. They validate snapshots, run evaluation gates, and promote tested releases. A current usage baseline and production adoption target were not supplied; those remain open decisions.

Source: [accepted hardened requirements](../elicitation-multimodal-project-knowledge-assistant/target.md).

## Journeys

### UJ-1 — Analyst explains an entity

1. An analyst asks what an entity is.
2. The assistant retrieves relevant HTML, diagrams, and extracted diagram representations.
3. The assistant returns a synthesized explanation based on retrieved evidence.
4. The analyst can see when evidence is ambiguous, conflicting, or insufficient.

Owning capabilities: CAP-3, CAP-4.

### UJ-2 — Developer traces a process

1. A developer asks which processes use an entity or asks for the main processing steps.
2. The assistant finds relevant diagrams through labels, concepts, relationships, and visual sequence descriptions.
3. The assistant combines the diagram sequence with detailed prose for individual steps.
4. The answer reports conflicts, missing evidence, or ambiguous notation instead of inventing a sequence.

Owning capabilities: CAP-2, CAP-3, CAP-4.

### UJ-3 — Release operator onboards a snapshot

1. A versioned corpus bundle is made available in Blob Storage by an external process.
2. Foundry IQ's Blob indexer discovers supplied HTML and image files and resolves references when possible.
3. The system records broken HTML links and continues processing the other supplied files.
4. The operator runs the labeled evaluation set and promotes the tested artifact through Dev and Prod using the protected pipeline.

Owning capabilities: CAP-1, CAP-5, CAP-6.

## Scope and non-goals

### In scope now

- Consume one versioned snapshot containing HTML, diagrams and images, metadata, source/version information, and license information.
- Use a Foundry IQ Blob indexer and skillset to discover and index the supplied snapshot; Search's Custom Web API skill calls the enrichment service's own FastAPI boundary directly at HTTPS `POST /v1/enrich`.
- Treat Blob Storage as an externally populated input. Uploading, publishing, organizing, and lifecycle management of files in Blob Storage are out of scope.
- Discover supplied files, resolve HTML references when possible, and report unresolved references.
- Continue ingestion when HTML contains broken links.
- Extract or generate searchable representations of supported diagrams.
- Search diagram-visible text, entities, processes, semantic concepts, relationships, and visual sequences.
- Retrieve original diagrams, generated descriptions, extracted entities and relationships, related HTML, and detailed step descriptions.
- Produce synthesized answers based on retrieved snapshot evidence.
- Report unreadable or ambiguous diagrams, source conflicts, and insufficient evidence.
- Create the initial labeled evaluation set and apply its release thresholds.
- Use Foundry IQ for knowledge-base retrieval and synthesis, with Microsoft Foundry for model configuration and the evaluation workflow.
- Operate separate Dev and Prod environments with configuration as code, protected secrets, GitHub CI/CD, and release provenance.
- Run two different Azure Container Apps in each DEV and PROD environment: the main React/FastAPI/retrieval application and the dedicated diagram-enrichment service, each with its own independently packaged container/image. Preserve independent packages in the monorepo and independent development, build, versioning, deployment, revisions, rollback, probes, readiness, and scaling now; neither a sidecar nor future extraction satisfies this boundary.
- Keep main application boot, readiness, and indexed-only retrieval independent of enrichment availability; enrichment is an ingestion-time dependency, not a live query dependency.
- Architecture revision 4 / AD-11 requires no communication between the Container Apps: no calls, callbacks, queues, mutual package imports, or mutual readiness probes. Main has no skill route, proxy, enrichment client/URL, or enrichment permission. Deny main identity access to enrichment and enrichment identity access to the main API. Each app has separate ingress; the enrichment HTTPS endpoint is externally reachable by managed Search, requires its managed-identity token for the enrichment API audience, and allowlists only the Search principal. A shared Container Apps environment per environment is permitted without configured application communication.

### Later, if approved

- Support additional project corpora after the single-corpus boundary is proven.
- Improve diagram coverage or extraction quality beyond the initial supported set.
- Add product capabilities that require live synchronization or a broader operating model.
- Add visible claim-status labels (for example, Explicit, Inferred, and Uncertain) and claim-level citations, with corresponding citation-coverage evaluation.

### Non-goals

- Live Confluence synchronization.
- Building the external Confluence export pipeline.
- Uploading, publishing, organizing, or managing the lifecycle of files in Blob Storage.
- Editing Confluence documentation.
- Supporting multiple unrelated project corpora in the initial initiative.
- General enterprise search.
- Automatic document authoring or process modification.

## OKRs

The accepted requirements provide initial release floors. Good and Excellent bands that require a baseline or a larger evaluation corpus remain open decisions in OQ-1.

### Objective 1 — Establish a complete and searchable evidence base

| ID | Measure | Baseline | Passable | Good | Excellent | Production measurement | Epics |
|---|---|---|---|---|---|---|---|
| **OKR-1 — Ingestion coverage** | Supplied HTML and image files with a recorded processing outcome | Unknown | Every supplied file has a processing outcome; broken HTML links do not fail ingestion | To be set after the corpus is inspected | To be set after the corpus is inspected | Ingestion report and release artifact | E01, E05 |
| **OKR-2 — Diagram understanding** | Accuracy of labeled diagram entities, processes, and relationships | Unknown | At least 80% | To be set after the labeled set is created | To be set after the labeled set is created | Evaluation run against the labeled diagram set | E02, E04 |

### Objective 2 — Answer questions with grounded multimodal evidence

| ID | Measure | Baseline | Passable | Good | Excellent | Production measurement | Epics |
|---|---|---|---|---|---|---|---|
| **OKR-3 — Evidence retrieval** | Required supporting evidence retrieved | Unknown | At least 90% | To be set after the evaluation set is created | To be set after the evaluation set is created | Evaluation cases with required evidence labels | E03, E04 |
| **OKR-4 — Answer correctness** | Evaluated answer correctness | Unknown | At least 80% | To be set after the evaluation set is created | To be set after the evaluation set is created | Labeled question-and-answer evaluation set | E03, E04 |
| **OKR-5 — Citation coverage (deferred)** | Important claims with relevant citations | Unknown | Deferred beyond the current release | Revisit when claim-level citations are introduced | Revisit when claim-level citations are introduced | Later-phase claim and citation evaluation | Later phase |
| **OKR-6 — Unsupported claims** | Critical unsupported claims in the acceptance set | Unknown | 0 | 0 | 0 | Red-team and acceptance evaluation results | E03, E04 |

### Objective 3 — Make releases repeatable and auditable

| ID | Measure | Baseline | Passable | Good | Excellent | Production measurement | Epics |
|---|---|---|---|---|---|---|---|
| **OKR-7 — Release traceability** | Releases recording corpus, application, and relevant AI configuration versions | None established | Every release records all three versions | Every release also retains the tested artifact and evaluation result | Production promotes the same tested artifact without rebuild where practical | Release provenance record and CI/CD records | E05 |

**Counter-metrics**

- **CM-1 — Abstention quality:** Track cases where the assistant abstains or reports uncertainty despite sufficient evidence. E04 owns the review. This prevents the unsupported-claim floor from being met by excessive non-answers.
- **CM-3 — Unresolved link rate:** Track unresolved HTML links by page and reference. E01 owns the review. This prevents broken links from being hidden while keeping them non-blocking.

## Invariants

- **INV-1 — Discover before indexing:** The Foundry IQ Blob indexer shall discover the supplied HTML and image files before indexing.
- **INV-2 — Broken links are non-blocking:** IF an HTML reference does not resolve to a supplied file, THEN the indexing pipeline shall record the unresolved reference and continue processing.
- **INV-3 — Derivatives are not authority:** The application shall treat a generated diagram description as a searchable derivative and not as authoritative evidence.
- **INV-4 — Claim status is visible (deferred):** Deferred to a later project phase; not an initial-release invariant.
- **INV-5 — Evidence is cited (deferred):** Claim-level citation requirements are deferred to a later project phase; not an initial-release invariant.
- **INV-6 — Ambiguity causes restraint:** IF a diagram is unreadable, ambiguous, or insufficiently supported, THEN the assistant shall report the limitation and abstain from inventing a process sequence.
- **INV-7 — Conflicts are surfaced:** IF diagram evidence conflicts with textual documentation, THEN the assistant shall report the conflict with the relevant source identifiers and snapshot version.
- **INV-8 — Snapshot boundary holds:** The application shall answer only from the supplied versioned snapshot and exclude evidence from an external or synchronized corpus.
- **INV-9 — Foundry is core infrastructure:** The application shall use Foundry IQ for knowledge-base retrieval and synthesis, and Microsoft Foundry for model configuration and evaluation workflow.
- **INV-10 — Environments remain separate:** The delivery system shall keep Dev and Prod environments separate.
- **INV-11 — Secrets remain protected:** The project shall store infrastructure and non-secret configuration as code and exclude secrets from Git.
- **INV-12 — Pipeline validation:** The delivery system shall build and test through GitHub CI/CD.
- **INV-13 — Dev deployment:** The delivery system shall deploy merges to Dev.
- **INV-14 — Production promotion:** The delivery system shall protect and audit Production promotion.
- **INV-15 — Release provenance is retained:** The release process shall record the corpus version, both application image digests and versions, indexed generation, and relevant AI configuration.

The release inventory records both apps as provenance without forcing paired deployment or peer HTTP compatibility tests. Promotion and rollback validate Search-to-enrichment skill/schema/auth compatibility and produced-index-schema-to-main retrieval compatibility; the retained persisted index is evidence flow, not live app communication.

## Shared nouns and seams

### Shared nouns

| Noun | Definition | Major states | Record holder |
|---|---|---|---|
| **Corpus Snapshot** | One versioned bundle of project documentation and assets | supplied, discovered, indexed | Versioned corpus bundle and ingestion record |
| **HTML Page** | Textual documentation in the snapshot | supplied, linked, indexed | Corpus bundle and search index |
| **Diagram Asset** | Original diagram or image supplied with the snapshot | supplied, linked, unreadable, indexed | Corpus bundle and search index |
| **Asset Reference** | A link from an HTML page to a supplied or missing asset | discovered, resolved, unresolved | Ingestion report |
| **Diagram Representation** | Extracted or generated entities, steps, labels, relationships, and semantic description, with source, service/contract version, model configuration, and indexed-generation provenance | generated, reviewed, indexed, superseded | Processing store and search index |
| **Retrieval Unit** | A linked item of HTML, image, representation, or step evidence | created, retrieved, linked | Retrieval layer |
| **Answer** | A synthesized response to an analyst or developer question based on retrieved snapshot evidence | requested, synthesized, delivered | Assistant interaction record |
| **Evaluation Case** | A labeled diagram or question with expected answer and evidence | drafted, labeled, evaluated, accepted | Evaluation repository |
| **Release Artifact** | Independently packaged and tested main or enrichment image plus version and configuration provenance; compatibility inventory records both digests, compatible contract versions, corpus, and indexed generation without requiring paired deployment | built, tested, promoted, deployed, rolled back | GitHub CI/CD and per-app environment record |
| **Main Application** | React UI, FastAPI API, and Foundry IQ retrieval only in one independently deployed Azure Container App per environment; no enrichment API integration | built, ready, deployed, scaled, rolled back | Main application package and delivery workflow |
| **Diagram Enrichment Service** | Own FastAPI API boundary in a different Azure Container App per environment, with direct Search-authenticated HTTPS ingress, independently packaged, versioned, deployed, and scaled | built, ready, deployed, scaled, rolled back | Enrichment package and delivery workflow |

### Seams

| External system or contract | What crosses the seam | Owner of the other side |
|---|---|---|
| Versioned documentation bundle | HTML, images, metadata, source version, and license | Source-bundle provider; synchronization is out of scope |
| Foundry IQ and Microsoft Foundry | Knowledge-base retrieval/synthesis, model configuration, evaluation workflow, and relevant configuration | Azure AI Foundry platform |
| Search and application data services | Indexed pages, diagrams, representations, retrieval units, and answers | Initiative implementation; Foundry IQ knowledge base is the selected retrieval service |
| Search → diagram enrichment | Direct Custom Web API batches at externally reachable HTTPS `POST /v1/enrich`; Search managed-identity token for the enrichment API audience, only Search principal allowlisted; record IDs, per-record outcomes, and correlation | E01 skill URI/audience integration; E02 owns FastAPI authentication and its own vision workload identity |
| Persisted indexed derivatives → main retrieval | Main reads indexed evidence through Foundry IQ; source, schema, corpus, and generation lineage persist independently of current enrichment deployment; no live app-to-app seam | E01/E02 produce indexed evidence; E03 consumes compatible index schema |
| GitHub | Source, pull requests, CI/CD workflows, artifacts, and promotion approvals | Repository and release operators |
| Dev environment | Tested artifact, non-secret configuration, and smoke-test results | Delivery pipeline |
| Prod environment | Protected promotion and deployed release record | Delivery pipeline and release approver |

## Capabilities Matrix

| ID | Capability | Owning Epics | OKRs Moved |
|---|---|---|---|
| **CAP-1 — Corpus discovery and ingestion** | Discover supplied files, resolve available references, report broken links, and prepare usable content for indexing. | E01 | OKR-1, OKR-7 |
| **CAP-2 — Diagram understanding** | Produce searchable representations of supported diagrams, including entities, processes, steps, labels, inputs, outputs, relationships, direction, and sequence. | E02 | OKR-2 |
| **CAP-3 — Cross-modal retrieval** | Retrieve linked HTML, original diagrams, generated representations, relationships, and step descriptions. | E03 | OKR-3 |
| **CAP-4 — Grounded assistant answers** | Synthesize answers from retrieved snapshot evidence; handle conflicts and insufficient evidence. | E03 | OKR-4, OKR-6 |
| **CAP-5 — Evaluation and quality gates** | Maintain labeled diagrams and questions and measure extraction, retrieval, correctness, and unsupported claims. | E04 | OKR-2, OKR-3, OKR-4, OKR-6 |
| **CAP-6 — Foundry delivery and operations** | Use Azure AI Foundry and operate repeatable Dev-to-Prod delivery with versioned configuration and audit records. | E00, E05 | OKR-7 |

## Epic map

### E00: Project foundation and environment bootstrap

Owns the initial technical foundation required by every product epic: the personal GitHub repository, independent main and enrichment package scaffolds without mutual imports, Bicep modules for two different Container Apps per DEV and PROD resource group, separate ingress and direct enrichment API identity/audience registration, Azure OIDC identities, independent GitHub Actions validation/build/deployment, immutable images, cost controls, telemetry defaults, and per-app smoke-test rails. E00 establishes Search-only enrichment access and denies both app identities access to the other API; E05 later hardens and operates these contracts.

Saved for this epic:

- The project is a personal portfolio with no expected production load.
- Free and consumption pricing is preferred.
- DEV and PROD use separate resource groups in one Azure subscription.
- The repository is hosted under the user's personal GitHub account.

### E01: Corpus onboarding and evidence contract

Owns CAP-1 and the shared Corpus Snapshot, HTML Page, Diagram Asset, and Asset Reference contracts. It delivers snapshot discovery, usable-file onboarding, and transparent ingestion diagnostics. A release operator can see which supplied files were processed and which HTML links were unresolved. It moves OKR-1 and OKR-7 and supplies E02 and E03 with source material.

Saved for this epic:

- The external Confluence export and synchronization pipeline remain out of scope.
- Broken links in HTML are acceptable and must not cause rejection of the entire snapshot.
- E01 owns the Custom Web API skill URI and audience for direct authenticated Search → enrichment HTTPS `POST /v1/enrich`, record correlation, and indexing outcomes; E02 owns its FastAPI API boundary, contract, and implementation.

### E02: Diagram understanding and representation

Owns CAP-2 and the Diagram Representation contract. It delivers searchable representations for supported diagrams, including visual entities, process structure, labels, and relationships. A developer can locate a diagram through concepts or sequence information that is only visible in the image. It moves OKR-2 and depends on E01.

Saved for this epic:

- Generated descriptions are search derivatives, not authoritative sources.
- The supported diagram set and extraction approach must be evaluated against representative diagrams.
- E02 delivers its own FastAPI service as an independently packaged Container App, versioned `POST /v1/enrich` batch/schema contract, Search-only authentication, request limits/timeouts, own vision workload identity/model configuration, and representation provenance.

### E03: Multimodal grounded assistant

Owns CAP-3 and CAP-4 and the Retrieval Unit and Answer contracts. It delivers analyst and developer journeys that combine original diagrams, representations, HTML, and step descriptions through Foundry IQ knowledge-base retrieval and synthesis. It moves OKR-3, OKR-4, and OKR-6 and depends on E01 and E02. Claim-status labels and claim-level citations are deferred.

Saved for this epic:

- The assistant must avoid inventing a sequence when evidence is unreadable, ambiguous, conflicting, or insufficient.
- Claim-status labels and claim-level citation behavior are out of scope for this phase.
- Retrieval consumes persisted indexed representations through Foundry IQ only; main contains no skill route/proxy/client/enrichment URL/permission, live enrichment calls, or enrichment-dependent boot/readiness.

### E04: Evaluation and quality gates

Owns CAP-5 and the Evaluation Case contract. It delivers a labeled set of approximately 10–20 diagrams and 20–30 representative questions with expected answers and required evidence. The team can grade extraction, retrieval, correctness, and unsupported claims before declaring implementation complete. Claim-status and citation-coverage evaluation are deferred. It moves OKR-2, OKR-3, OKR-4, and OKR-6 and consumes E01 through E03.

Saved for this epic:

- Initial release thresholds are 80% extraction accuracy, 90% required evidence retrieval, 80% answer correctness, and zero critical unsupported claims. Citation coverage is deferred.
- Thresholds remain provisional until the evaluation corpus exists.
- Integration gates cover direct Search → enrichment skill/schema/auth, produced index schema → main retrieval compatibility, record correlation, and persisted evaluation/indexed-generation lineage. Negative gates prove no app calls in either direction, denied mutual API identity access, and independent boot/probes/readiness/rollouts/scaling.

### E05: Foundry delivery and release operations

Owns CAP-6 and the Release Artifact contract. It delivers documented Azure AI Foundry usage, separate Dev and Prod environments, configuration-as-code, protected secrets, independent per-app GitHub CI/CD, rollout, promotion, rollback, direct-ingress smoke validation, and release provenance. A release operator can identify both image digests, contract versions, corpus, indexed generation, and AI configuration used by a deployment. Inventory does not force paired deployment or peer HTTP tests; each app validates its own ingress/lifecycle and the Search skill or persisted index schema it owns. It moves OKR-1 and OKR-7 and consumes E04 results.

Saved for this epic:

- Pull requests must run automated validation.
- Merges must deploy to Dev.
- Production promotion must be protected and auditable.
- The same tested artifact should be promoted where practical.

**First epic: E00 — Project foundation and environment bootstrap.** The product epics cannot be implemented reproducibly until the repository, environments, deployment identity, CI/CD, and smoke-test rails exist. After E00, E01 remains the first product epic because the assistant cannot produce trustworthy multimodal answers until supplied files and unresolved links are visible. The least certain product epic is E02 because diagram quality and supported diagram types must be tested against the actual evaluation set.

## Deferred decisions and risks

### Deferred decisions

| ID | Decision or open question | Settled by | Needed when |
|---|---|---|---|
| **OQ-1 — Evaluation bands** | What Good and Excellent thresholds should replace the provisional release floors after the labeled set is created? | E04 | Before final acceptance thresholds are baselined |
| **OQ-2 — Foundry configuration** | Which Azure AI Foundry model, agent, evaluation, and deployment capabilities will be used? | E05 with E03 | Before implementation design |
| **OQ-3 — Search and storage design** | Which search index, application data store, and evidence-linking model will hold the shared nouns? | E01 and E02 | Before ingestion implementation |
| **OQ-4 — Corpus version policy** | How are corpus versions identified, retained, replaced, and selected for an answer? | E01 | Before the first release |
| **OQ-5 — Release approval ownership** | Which named people or groups approve Dev validation and Production promotion? | E05 | Before CI/CD implementation |
| **OQ-6 — User access model** | What authentication and authorization rules apply to analysts and developers? | E03 and E05 | Before exposing the assistant beyond the portfolio demo |

### Initiative-level risks

| Risk | Mitigation |
|---|---|
| Diagram quality or notation prevents reliable extraction. | Measure representative diagrams in E04, preserve uncertainty, and abstain rather than inventing sequence. |
| Cross-modal links fail, so answers retrieve only HTML or only diagrams. | Model linked retrieval units and test required evidence in E03 and E04. |
| Generated descriptions are mistaken for authoritative evidence. | Enforce INV-3 and retain links from generated representations to original page or image evidence. |
| Text and diagram evidence conflict. | Enforce INV-7 and include conflict cases in evaluation. |
| Manual environment changes make Dev and Prod non-reproducible. | Store configuration as code, protect secrets, and make promotion auditable in E05. |
| A successful deployment bypasses evaluation or artifact traceability. | Gate release on build, tests, corpus checks, evaluation checks, smoke tests, and an auditable release artifact. |

### Release gates

1. Ingestion records a processing outcome for every supplied HTML and image file.
2. Unresolved HTML links are reported and do not block corpus ingestion.
3. The evaluation set runs and reports all current-release thresholds: diagram understanding, required evidence retrieval, answer correctness, and critical unsupported claims. Claim-status and citation-coverage targets are deferred.
4. Pull-request build and automated validation pass.
5. Dev deployment and smoke validation pass.
6. Production promotion is protected, approved, and records release provenance.

## References

- architecture spine — [Multimodal Project Knowledge Assistant — Architecture Spine](arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md), especially AD-1–AD-8, AD-11, and the capability map.

## Notes

- Decision: 2026-12-21 Adopt the PRD Epic Map verbatim as five epics in the documented order: E01 corpus onboarding, E02 diagram understanding, E03 grounded assistant, E04 evaluation, and E05 Foundry delivery.
- Decision: 2026-12-21 Add E00 project foundation and environment bootstrap before E01. E00 is an enabling epic and does not change the five product epics or their capability ownership.
- Decision: 2026-12-21 Sequence E02 after E01, E03 after E01 and E02, E04 after E01 through E03, and E05 after E04 because each epic consumes the preceding evidence or release-gate output.
- Decision: 2026-12-22 Adopt the final architecture spine as the cross-epic implementation contract. Resolve E02's separate-image-provider conflict in favor of its in-app FastAPI Custom Web API skill route and internal diagram-enrichment module; keep the existing epic scope and order.
- Decision: 2026-12-22 Supersede the preceding internal-module/single-app deployment decision with architecture revision 3: two different Azure Container Apps per DEV and PROD, each independently packaged, developed, built, versioned, deployed, revised, rolled back, and scaled now. Retain the main `/api/skills/diagram/v1` Search-authenticated proxy; call configured internal HTTPS enrichment `/v1/enrich` with managed-identity Entra audience authentication and allowlisted main principal; enrichment uses its own vision workload identity. Preserve monorepo package independence, main boot/readiness/indexed-retrieval isolation, and per-app promotion/rollback compatibility rather than forced paired releases.
- Parked: OKR-5 — Claim-level citation coverage is deferred to a later project phase; no current-release epic owns it.
- Decision: 2026-12-22 Architecture revision 4 / AD-11 explicitly supersedes revision 3's main-proxy/internal-service/app-to-app authentication decision above. Search calls enrichment's own FastAPI HTTPS `POST /v1/enrich` directly with a Search managed-identity token for the enrichment API audience and only Search principal allowlisted. Both apps retain separate ingress and independent lifecycles, with no configured/app communication, mutual imports, or mutual readiness probes; main has no skill route/proxy/client/enrichment URL/permission, and neither app identity can access the other API. Persisted indexed derivatives via Foundry IQ are retained evidence flow only. Both digests remain provenance, not a peer HTTP contract or paired-release requirement. Earlier decisions remain superseded history.
