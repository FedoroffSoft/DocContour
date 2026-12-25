---
tracker_id: ""
type: epic
title: "Project foundation and environment bootstrap"
parent: "initiative-multimodal-project-knowledge-assistant"
covers: ["CAP-6"]
okrs: ["OKR-7"]
invariants: ["INV-9", "INV-10", "INV-11", "INV-12", "INV-13", "INV-14", "INV-15"]
sources:
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md"
  - "_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md"
companions: []
after: []
refined: false
risk: medium
---

# Project foundation and environment bootstrap

## Description

This enabling epic creates the personal GitHub repository, independent main and diagram-enrichment package scaffolds in the monorepo, the initial Bicep modules, and separate DEV and PROD Azure resource groups with two different Azure Container Apps each. It establishes the identity, independent per-app CI/CD, cost, telemetry, and smoke-test rails required before E01–E05 implement product capabilities.

## Outcome

The project has a reproducible repository and Azure foundation. A pull request is validated by GitHub Actions. A merge to `main` deploys the affected app's tested artifact to DEV through Azure OIDC. A protected per-app workflow can promote that same artifact to PROD without deploying its unchanged peer. Both environments are provisioned from Bicep and keep their resources, configuration, identities, and telemetry separate.

## Technology baseline

- Personal GitHub repository.
- GitHub Actions with `dev` and `prod` environments.
- Azure OIDC through environment-specific user-assigned managed identities.
- Azure Bicep modules and environment parameter files.
- Main Python/FastAPI API with React/TypeScript UI and retrieval only in one container/image; enrichment owns its own FastAPI API boundary in a separate independently packaged container/image. Preserve independent packages without mutual imports and local development workflows in the monorepo.
- Two different Azure Container Apps per DEV and PROD environment using the Consumption profile; independent development, build, version, deploy, revisions, rollback, probes, readiness, and scaling from the start, not a sidecar or future extraction.
- Azure Blob Storage, Azure AI Search, Microsoft Foundry, Application Insights, Log Analytics, and Key Vault.
- GitHub Container Registry with immutable commit-SHA image tags.

## Initial technical steps

1. Create the public personal GitHub repository, subject to corpus licensing, and establish README, license, contribution guidance, security guidance, `.gitignore`, branch protection, and repository rules.
2. Create independent main and enrichment package scaffolds, local development commands, per-app health endpoints, test harnesses, Dockerfiles and image build contexts, plus the main placeholder UI.
3. Create Bicep module boundaries, naming/tagging conventions, environment parameter files, validation commands, and independently targetable deployment entry points for both Container Apps.
4. Bootstrap Azure and GitHub trust: resource groups, environment-specific user-assigned identities, federated credentials, least-privilege role assignments, and GitHub variables. Define enrichment API identity/audience registration and Search managed-identity principal allowlisting directly in IaC; deny main identity access to enrichment and enrichment identity access to the main API.
5. Provision DEV resources from Bicep: Container Apps, Blob Storage, AI Search, Foundry project/resources, Key Vault, Application Insights, Log Analytics, and required access policies.
6. Provision PROD resources from the same Bicep modules with separate names, configuration, identities, data, and monitoring. Keep PROD deployment behind a protected GitHub environment.
7. Implement independent per-app pull-request validation, build/version/image publication, merge-to-DEV deployment, revision/rollback workflows, DEV smoke tests, and protected PROD promotion without rebuilding. Release inventory records both digests as provenance without paired deployment or peer HTTP tests; validate direct Search skill/schema/auth and persisted-index-schema-to-main retrieval compatibility.
8. Add budget alerts, telemetry caps, structured logging defaults, dependency/security scanning, Bicep what-if checks, and operational documentation.
9. Confirm the representative corpus bundle, license, source version, and local test fixture required by E01. Do not commit restricted source material.

## Done when

- The repository exists under the user's personal GitHub account, targets public visibility, and has corpus licensing compatible with publication.
- `main` is protected by pull requests and required validation checks.
- DEV and PROD GitHub environments exist with documented protection rules.
- Azure OIDC deploys without a long-lived Azure credential stored in GitHub.
- DEV and PROD resource groups contain separate managed resources and identities.
- Bicep lint, build, and what-if checks run in CI.
- A merge to `main` deploys an immutable image to DEV and runs smoke tests.
- PROD promotion requires an explicit protected workflow action, allows the solo owner to self-approve, and records the approver.
- The promoted PROD image is the tested image, identified by commit SHA or digest.
- Budget and telemetry caps are configured before model calls are enabled.
- The repository documents local setup, Azure prerequisites, deployment flow, cost controls, and rollback/cleanup steps.
- E01 has a licensed or explicitly approved representative corpus input and a processing fixture.
- Each environment has different main and enrichment Container Apps, each with one independently packaged image, separate workload identity, probes, readiness, and scaling configuration.
- Each app has separate ingress. Enrichment's externally reachable HTTPS `POST /v1/enrich` is callable directly by managed Search, not stranded behind main or internal-only: require a Search managed-identity token for the enrichment API audience and allowlist only the Search principal. Enrichment has its own workload identity for vision.
- Main contains no skill route/proxy/client/enrichment URL/permission. Neither app calls the other through HTTP, callbacks, or queues; no mutual imports or mutual readiness probes are configured. Main identity cannot access enrichment, and enrichment identity cannot access main API. The apps may share a Container Apps environment per DEV/PROD without configured application communication.
- Main boot, readiness, and indexed retrieval do not depend on enrichment availability. Per-app deployment, revision, rollback, and smoke-test rails exist now.

## Boundaries

- Non-goal: Implementing corpus ingestion, diagram extraction, retrieval, answer generation, or evaluation logic.
- Non-goal: Creating a production-grade multi-subscription landing zone.
- Non-goal: Private networking, AKS, API Management, a message bus, or a dedicated database.
- Touch point: Every later epic consumes the repository, environment configuration, identity, CI/CD, and release provenance rails.

## Suggested stories

| Story | Purpose |
|---|---|
| E00-S1 | Create and govern the personal GitHub repository |
| E00-S2 | Scaffold the modular application and local developer workflow |
| E00-S3 | Create Bicep modules and environment configuration |
| E00-S4 | Establish Azure OIDC identities and least-privilege access |
| E00-S5 | Provision the DEV environment |
| E00-S6 | Provision the PROD environment and protection |
| E00-S7 | Build GitHub Actions validation and DEV deployment |
| E00-S8 | Add immutable promotion, smoke tests, provenance, budgets, and telemetry caps |
| E00-S9 | Stage the licensed corpus fixture and hand off to E01 |

## References

- parent — `_bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md`
- architecture spine — `_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md`

## Notes

- Decision: 2026-12-22 Adopt architecture revision 3's two independently packaged Container Apps per DEV and PROD, independent monorepo packages and delivery workflows, and compatibility inventory without forced paired deployment.
- Decision: 2026-12-22 Architecture revision 4 / AD-11 supersedes revision 3's proxy and app-to-app authentication foundation: provision separate ingress and direct Search-to-enrichment API identity/audience registration in IaC, with Search-only access and denied mutual app API access. Preserve independent packaging/lifecycles and both-digest provenance; no peer HTTP compatibility tests.
