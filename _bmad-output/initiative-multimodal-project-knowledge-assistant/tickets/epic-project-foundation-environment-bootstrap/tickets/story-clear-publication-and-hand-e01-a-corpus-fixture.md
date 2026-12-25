---
id: 6
type: story
title: "Clear publication and hand E01 a corpus fixture"
parent: epic-project-foundation-environment-bootstrap
covers: ["E00-REQ-15", "E00-REQ-16"]
after: []
refined: true
hitl: true
risk: medium
---

# Clear publication and hand E01 a corpus fixture

## Description

The owner provides a representative corpus and confirms the permitted uses. Engineering stages an approved versioned input and a reproducible fixture for E01.

## Requirements

- **E00-REQ-15 — Rights evidence:** The owner shall record the permitted uses for the repository, GHCR images, and the proposed corpus.
- **E00-REQ-15 — Publication refusal:** IF corpus rights remain unconfirmed, THEN the owner shall withhold public repository and GHCR publication.
- **E00-REQ-15 — Restricted material:** The repository and build outputs shall exclude restricted source material.
- **E00-REQ-16 — Handoff details:** The corpus handoff shall identify the source version, license or explicit approval, and access instructions.
- **E00-REQ-16 — Processing fixture:** The handoff shall provide a runnable fixture representing versioned HTML and diagram inputs for E01.

## Invariants & Boundaries

- Clearing the fixture does not implement E01 ingestion, export, storage lifecycle, or indexing.

## Verification

| Case | Input | Expected result | Check |
|---|---|---|---|
| Cleared material | Candidate corpus and permission record | Source version and permitted uses are documented, including any approved private-only access | Owner records the decision in the E00 handoff |
| Unclear rights | Candidate material without evidence | Public repository and GHCR visibility changes require recorded clearance; private app delivery remains independent; restricted data stays outside Git and images | Inspect the owner's publication procedure, package visibility, and reviewed Git/image contents |
| E01 handoff | Approved version and instructions | An E01 operator can obtain the correct approved input and run the fixture setup | Follow the recorded instructions in a clean checkout |

Verify: The E01 operator receives an approved versioned input and can load the fixture without committing or publishing restricted assets.

## References

- parent — [E00 handoff](../epic-project-foundation-environment-bootstrap.md#epic-inception-handoff)

## Notes

- The owner supplies a candidate and approves rights. Engineering checks the license evidence, documents restrictions, and stages the approved fixture or reports a replacement is needed.
- Risk: unclear rights can expose restricted content or leave E01 without representative input.
