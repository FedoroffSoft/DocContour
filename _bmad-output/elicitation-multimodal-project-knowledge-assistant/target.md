# Multimodal Project Knowledge Assistant — Hardened Requirements

## 1. Purpose

Build a portfolio application using Azure AI Foundry that answers analysts' and developers' questions over a fixed snapshot of an open-source project's Confluence documentation.

The application must combine textual documentation and technical diagrams to answer questions about entities, processes, steps, and relationships.

## 2. Users

- Analysts working on the software project.
- Developers working on the software project.

## 3. Corpus boundary

The application consumes one versioned snapshot containing:

- HTML pages;
- referenced diagram and image files;
- page and image metadata;
- source project/version information;
- license information;

The external Confluence export and synchronization pipeline are out of scope.

Discovering the supplied HTML and image files and preparing their content for search are in scope. The application should resolve HTML references when possible and report unresolved references. Broken links in HTML are acceptable and must not cause the application to reject the entire snapshot.

## 4. Functional requirements

### FR-1: Natural-language questions

Users must be able to ask questions such as:

- “What is Entity1?”
- “Which processes use Entity1?”
- “What are the main steps for processing Entity1?”
- “Which diagram shows the relationship between Entity1 and ProcessA?”

### FR-2: Diagram understanding

For each supported diagram, the application must extract or generate:

- entities;
- systems and actors;
- processes;
- ordered steps;
- labels and embedded text;
- inputs and outputs;
- relationships;
- direction and sequence;
- a searchable semantic description.

The generated description is a search derivative, not the authoritative source.

### FR-3: Diagram-based search

Users must be able to find diagrams through:

- visible text in the diagram;
- entity names;
- process names;
- semantic concepts;
- relationships;
- descriptions of visual sequences.

A concept that appears only visually must be searchable through its extracted or generated representation.

### FR-4: Cross-modal retrieval

When relevant, the assistant must retrieve and use:

- the original diagram;
- the generated diagram description;
- extracted entities and relationships;
- related HTML text;
- detailed descriptions of individual process steps.

If only one modality is available, the answer must make that limitation clear.

### FR-5: Process description

For a sequence or processing diagram, the assistant must combine:

- the main sequence shown in the diagram;
- detailed prose descriptions of each step;
- inferred relationships between entities and processes.

### FR-6: Controlled inference (deferred)

Claim-level labels such as Explicit, Inferred, and Uncertain are deferred to a later project phase. Current-release behavior still must avoid inventing unsupported process sequences and must report ambiguity or insufficient evidence as described in FR-8.

### FR-7: Evidence and citations (deferred)

Claim-level citations and requirements to cite important claims are deferred to a later project phase. Foundry IQ may return source references with synthesized answers, but current-release acceptance does not require citations attached to individual claims.

### FR-8: Conflict and uncertainty handling

The assistant must:

- report when a diagram is unreadable or ambiguous;
- avoid inventing a process sequence;
- surface conflicts between diagram evidence and textual documentation;
- state when the snapshot does not contain enough evidence.

## 5. Evaluation requirements

Before implementation is considered complete, create a labeled evaluation set containing approximately:

- 10–20 representative diagrams;
- manually labeled entities, processes, and relationships;
- 20–30 representative user questions;
- expected answers and required evidence.

Initial proposed release thresholds:

- all supplied HTML and image files have a processing outcome, while broken HTML links do not fail corpus ingestion;
- at least 80% accuracy for evaluated diagram entities, processes, and relationships;
- at least 90% retrieval of required supporting evidence;
- at least 80% answer correctness;
- zero critical unsupported claims in the acceptance set.

Claim-status labeling and citation-coverage targets are deferred to a later project phase and are not initial-release gates.

A critical unsupported claim is an incorrect assertion about an entity, process, or sequence that is presented as fact.

## 6. Azure AI Foundry requirements

The application must use Foundry IQ for knowledge-base retrieval and synthesis, with Microsoft Foundry for model configuration and evaluation workflow.

The project must document:

- which Foundry capabilities are used;
- model and prompt configuration;
- evaluation approach;
- limitations and trade-offs;
- how the application is deployed and operated.

## 7. Environment and delivery requirements

- Dev and Prod must be separate environments.
- Infrastructure and non-secret configuration must be stored as code.
- Secrets must not be committed to Git.
- GitHub CI/CD must build, test, and deploy the application.
- Pull requests must run automated validation.
- Merges must deploy to Dev.
- Production promotion must be protected and auditable.
- The same tested artifact should be promoted where practical.
- Releases must record the corpus version, application version, and relevant AI configuration.

## 8. Out of scope

- Live Confluence synchronization.
- Building the external Confluence export pipeline.
- Editing Confluence documentation.
- Multiple unrelated project corpora.
- General enterprise search.
- Automatic document authoring or process modification.
