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

A developer can run and validate either scaffold from the existing repository. The repository owner enables the required PR checks on `main`.

## Requirements

- **E00-REQ-01 — Local startup:** Each package shall start independently with its own local development command.
- **E00-REQ-01 — Local health:** Each scaffold shall expose its own health endpoint.
- **E00-REQ-01 — Independent image:** Each package shall build one image from its own Dockerfile, build context, and dependency lock.
- **E00-REQ-01 — Main placeholder:** The main image shall serve the React/TypeScript placeholder UI alongside its FastAPI API.
- **E00-REQ-02 — Required checks:** GitHub Actions shall validate changed packages through isolated tests, dependency scans, and independent image builds.
- **E00-REQ-02 — Failed PR:** IF a required check fails, THEN the protection on `main` shall prevent the pull request from merging.
- **E00-REQ-06 — Package isolation:** Each app shall run without importing the other package or using its configuration.
- **E00-REQ-06 — Structural isolation:** CI shall check that neither app declares peer routes, clients, URLs, credentials, permissions, callbacks, queues, imports, or readiness probes.
- **E00-REQ-07 — Offline validation:** The pull-request workflow shall lint and build Bicep changes without applying them.
- **E00-REQ-17 — Contributor setup:** The repository shall document local commands, Azure prerequisites, contribution rules, and security reporting.

## Invariants & Boundaries

- `INV-11` — protected secrets; `INV-12` — pipeline validation.
- This story owns the runnable Bicep seed; the DEV deployment story extends it. Proceed with local scaffolding and offline validation while GitHub checks plan and visibility support. Run the live `main` protection check after the [GitHub investigation](spike-verify-protected-github-promotion-for-a-solo-owner.md) records its branch-protection finding; that check does not wait on the PROD approver.

## Verification

| Case | Input | Expected result | Check |
|---|---|---|---|
| Independent startup | Run each package with the other stopped | Each health endpoint responds; main serves its placeholder UI | Follow the local quickstarts |
| Structural isolation | Source, dependency locks and deployment configuration | No peer integration or readiness dependency; main has no skill route or proxy | Inspect the automated boundary checks |
| PR checks | One-app PR, then a failing test in that app | Affected checks run; failing check prevents merge | Inspect GitHub Actions and protected `main` |
| Offline IaC | Bicep change | Lint and build run without a cloud apply | Inspect workflow output |
| Repository setup | Clean checkout | README, license, contribution and security guidance, and `.gitignore` exist; no credentials are needed for local checks | Follow setup instructions |

Verify: Build both images independently and inspect a one-app PR with a required check that fails.

## References

- parent — [E00 requirements](../epic-project-foundation-environment-bootstrap.md#requirements)
- architecture — [Structural seed and operations](../../../arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md#structural-seed-and-operations)

## Notes

- Risk: a misconfigured required check lets a broken scaffold reach the deploy workflow.
