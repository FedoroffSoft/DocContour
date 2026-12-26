---
id: 1
type: story
title: "Develop and validate either app"
parent: epic-project-foundation-environment-bootstrap
covers: ["E00-REQ-01", "E00-REQ-02", "E00-REQ-06", "E00-REQ-07", "E00-REQ-17"]
invariants: ["INV-11", "INV-12"]
context: ["_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md"]
after: []
refined: true
hitl: true
risk: medium
---

# Develop and validate either app

## Description

A developer can run and validate the diagram-enrichment scaffold from the existing repository. The repository owner enables the required PR checks on `main`.

## Requirements

- **E00-REQ-01 — Local startup:** The enrichment package shall start with its own local development command.
- **E00-REQ-01 — Local health:** The enrichment scaffold shall expose its own health endpoint.
- **E00-REQ-01 — Independent image:** The enrichment package shall build one image from its own Dockerfile, build context, and dependency lock.
- **E00-REQ-02 — Required checks:** GitHub Actions shall validate changes affecting enrichment through isolated tests, dependency scans, and an independent image build.
- **E00-REQ-02 — Failed PR:** IF a required check fails, THEN the protection on `main` shall prevent the pull request from merging.
- **E00-REQ-06 — Package isolation:** Enrichment shall run without importing or using configuration from the future main app.
- **E00-REQ-06 — Structural isolation:** CI shall check enrichment source, locks, and deployment configuration for dependencies on main.
- **E00-REQ-07 — Offline validation:** The pull-request workflow shall lint and build Bicep changes without applying them.
- **E00-REQ-17 — Contributor setup:** The repository shall document local commands, Azure prerequisites, contribution rules, and security reporting.

## Invariants & Boundaries

- `INV-11` — protected secrets; `INV-12` — pipeline validation.
- The main scaffold, React/TypeScript placeholder, and reciprocal isolation checks are outside E00.
- This story owns the runnable Bicep seed; the DEV deployment story extends it. Proceed with local scaffolding and offline validation while GitHub checks plan and visibility support. Run the live `main` protection check after the [GitHub investigation](spike-verify-protected-github-promotion-for-a-solo-owner.md) records its branch-protection finding; that check does not wait on the PROD approver.

## Verification

| Case | Input | Expected result | Check |
|---|---|---|---|
| Independent startup | Run the enrichment package from a clean checkout and run its image | Enrichment health responds in both modes | Follow the enrichment quickstart |
| Structural isolation | Enrichment source, dependency lock, and deployment configuration | No dependency on main | Inspect the automated boundary check |
| PR checks | Enrichment PR with a failing test | Required enrichment checks run; failing check prevents merge | Inspect GitHub Actions and protected `main` |
| Offline IaC | Bicep change | Lint and build run without a cloud apply | Inspect workflow output |
| Repository setup | Clean checkout | README, license, contribution and security guidance, and `.gitignore` exist; no credentials are needed for local checks | Follow setup instructions |

Verify: Build the enrichment image from its own context and inspect an enrichment PR with a required check that fails.

## References

- parent — [E00 requirements](../epic-project-foundation-environment-bootstrap.md#requirements)
- architecture — [Structural seed and operations](../../../arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md#structural-seed-and-operations)

## Notes

- Risk: a misconfigured required check lets a broken scaffold reach the deploy workflow.
