# Red Team

## Attacker's plan

1. Feed the system a diagram with small labels, crossing arrows, or ambiguous notation. Let it produce a confident but incorrect process sequence.
2. Ask a question whose answer requires joining a diagram with prose from another page. Let retrieval return only one modality.
3. Let a generated diagram description become the only searchable representation, then make the answer cite the description rather than the original image.
4. Provide text that conflicts with the diagram. Let the assistant silently choose one source.
5. Deploy the same configuration to Dev and Prod with an environment variable changed manually, then claim the environments are reproducible.
6. Run a GitHub pipeline that deploys successfully but has no evaluation gate, rollback path, or artifact traceability.

## Hardening

- Add an abstention path for unreadable or ambiguous diagrams; return the uncertainty and request review rather than inventing a sequence.
- Model cross-modal evidence as linked retrieval units so answers can combine HTML, image, extracted structure, and detailed step descriptions.
- Make generated descriptions an index, not authoritative evidence. Cite the original page/image and show the extracted or inferred claim.
- Detect and report conflicting sources, including document identifiers and snapshot version.
- Define environment configuration as versioned code with protected secrets, explicit promotion, and no undocumented manual changes.
- Require CI/CD gates for build, tests, corpus/evaluation checks, deployment smoke tests, and an auditable release artifact.

## Proposed changes

- Add requirements for quality thresholds, abstention, conflict reporting, provenance, and corpus-version display.
- Add a formal environment and pipeline acceptance section.
- Treat the generated diagram description as a searchable derivative artifact, never as the sole source of truth.
