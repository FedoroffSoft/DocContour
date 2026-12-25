# Assumption Audit

## Assumptions

| Assumption | Confidence | Impact if false | Stress test |
|---|---:|---:|---|
| The snapshot has a stable version, complete HTML, and resolvable image references. | Medium | High | Require a corpus manifest and reject incomplete bundles before indexing. |
| Diagram types and visual quality are suitable for reliable semantic extraction. | Low | High | Create a representative labeled diagram set and measure extraction accuracy by diagram type. |
| The assistant can infer process steps without producing misleading answers. | Low | Critical | Separate explicit and inferred claims, require evidence links, and measure unsupported inference rate. |
| HTML prose and diagrams can be linked to the same entities/processes. | Medium | High | Preserve page/image/section identifiers and test cross-modal questions against expected evidence. |
| “Azure AI Foundry application” has a sufficiently precise meaning. | Medium | Medium | Define which model, agent, evaluation, deployment, or orchestration responsibilities must use Foundry. |
| Dev/Prod and configuration-as-code requirements are testable. | Low | High | Define promotion rules, environment-specific configuration, secret handling, and pipeline gates. |

## Three weakest assumptions

1. **Reliable diagram understanding.** A demo can succeed on a few clean diagrams while failing on the actual corpus. The requirement needs a representative evaluation set and a minimum quality threshold.
2. **Safe inference.** Inference can create a convincing but false process. Every inferred claim needs an inference label, source evidence, and a confidence/uncertainty signal.
3. **Corpus completeness and linking.** Missing images or broken HTML references can silently remove the most important evidence. Ingestion must validate and report the corpus before indexing.

## Proposed changes

- Replace “one short snapshot” with a versioned corpus contract containing a manifest, page count, image count, source version, license, and validation status.
- Define a diagram evaluation set with labeled entities, steps, and relationships.
- Require answer provenance at claim level, including whether each claim is explicit or inferred.
- Define Dev/Prod and CI/CD acceptance criteria instead of leaving them as implementation aspirations.
