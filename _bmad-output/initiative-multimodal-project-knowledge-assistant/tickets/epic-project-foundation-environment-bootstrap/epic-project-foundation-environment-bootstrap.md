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
refined: true
risk: medium
---

# Project foundation and environment bootstrap

## Description

This enabling epic configures the existing personal GitHub repository, creates independent main and diagram-enrichment package scaffolds in the monorepo, and provisions separate DEV and PROD Azure resource groups from Bicep with two different Azure Container Apps each. It establishes the identity, independent per-app CI/CD, cost, telemetry, and smoke-test rails required before E01–E05 implement product capabilities.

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

1. Configure the existing personal GitHub repository: establish README, license, contribution guidance, security guidance, `.gitignore`, branch protection, and repository rules. Confirm corpus licensing before public publication.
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

## Requirements

- **E00-REQ-01 — Independent development:** The repository shall provide independently runnable, testable, and buildable scaffolds for main and enrichment.
- **E00-REQ-02 — Required PR validation:** The GitHub repository shall require pull requests with passing validation before changes merge to `main`.
- **E00-REQ-03 — Environment isolation:** Bicep shall provision separate DEV and PROD resources in the existing subscription, with two independently operated Container Apps in each environment.
- **E00-REQ-04 — Deployment identity:** Each GitHub deployment environment shall authenticate to Azure through a separate least-privilege federated identity.
- **E00-REQ-05 — Direct enrichment authorization:** The enrichment scaffold shall permit only its environment's Search principal to invoke the skill endpoint with a valid token for its API audience.
- **E00-REQ-06 — Application independence:** Each app shall operate without calling, importing, or depending on the readiness of the other app.
- **E00-REQ-07 — Environment preflight:** The delivery pipeline shall run Bicep lint, build, and what-if checks before applying environment changes.
- **E00-REQ-08 — Cost controls:** The delivery operator shall configure approved budget alerts and telemetry caps before enabling model calls.
- **E00-REQ-09 — Environment telemetry:** Each environment shall collect redacted application telemetry and supported service diagnostics in its own monitoring resources.
- **E00-REQ-10 — DEV release:** WHEN app changes merge to `main`, GitHub Actions shall deploy the affected app's immutable tested image to DEV.
- **E00-REQ-11 — Protected PROD release:** WHEN the owner approves a PROD promotion, GitHub Actions shall promote the exact DEV-tested digest for the selected app.
- **E00-REQ-12 — Independent rollback:** WHEN an operator requests a rollback, GitHub Actions shall restore the selected app's accepted revision without changing the peer revision.
- **E00-REQ-13 (OKR-7) — Release evidence:** The release inventory shall link both app versions and digests to corpus, indexed generation, AI configuration, and release evidence.
- **E00-REQ-14 — Compatibility checks:** The delivery pipeline shall verify Search skill authentication and schema separately from persisted-index schema compatibility with main.
- **E00-REQ-15 — Publication gate:** IF corpus rights remain unconfirmed, THEN the repository owner shall withhold public repository and GHCR publication.
- **E00-REQ-16 — E01 fixture:** The corpus operator shall give E01 a versioned, licensed or explicitly approved representative input and a reproducible processing fixture.
- **E00-REQ-17 — Operator documentation:** The repository shall document local setup, Azure prerequisites, deployment, cost controls, rollback, and cleanup.
- **E00-REQ-18 — API identity isolation:** Each API shall reject the other application's workload identity.
- **E00-REQ-19 — Failed release gate:** IF a required release check fails, THEN the promotion workflow shall leave the accepted PROD revision unchanged.

## Invariants

These are inherited from the [initiative invariants](../../initiative-multimodal-project-knowledge-assistant.md#invariants).

- **INV-9 — Foundry is core infrastructure:** The application shall use Foundry IQ for knowledge-base retrieval and synthesis, and Microsoft Foundry for model configuration and evaluation workflow.
- **INV-10 — Environments remain separate:** The delivery system shall keep Dev and Prod environments separate.
- **INV-11 — Secrets remain protected:** The project shall store infrastructure and non-secret configuration as code and exclude secrets from Git.
- **INV-12 — Pipeline validation:** The delivery system shall build and test through GitHub CI/CD.
- **INV-13 — Dev deployment:** The delivery system shall deploy merges to Dev.
- **INV-14 — Production promotion:** The delivery system shall protect and audit Production promotion.
- **INV-15 — Release provenance is retained:** The release process shall record the corpus version, both application image digests and versions, indexed generation, and relevant AI configuration.

## Epic Inception handoff

The owner confirmed that the Azure subscription has been acquired and the GitHub repository has been created. Use both existing assets. The completion checks above still apply, including repository protection, environment isolation, and verified deployment.

| Open item | Owner | Needed before |
|---|---|---|
| Record the target subscription ID, Entra tenant, and Azure region. Verify regional service availability, relevant quotas, and permissions for identity registration and role assignments. | Owner confirms the target; engineering verifies it | First Azure apply |
| Approve initial DEV/PROD spend and alert recipients. Select initial Search SKUs and telemetry caps. Check Free-tier feature fit and availability; one subscription cannot host two Free Search services. Recheck real-corpus fit and the PROD tier before promotion. | Owner approves spend; engineering proposes settings | Provisioning billable resources; budget alerts and telemetry caps must be in place before model calls |
| Record the exact GitHub `owner/repo` and solo PROD approver. Verify `main` and environment protections on the current plan and visibility, including audited self-approval. Bind Azure OIDC to the exact repo and `dev`/`prod` environments. | Owner confirms repo and approver; engineering verifies and configures | GitHub-to-Azure federation and protected promotion |
| Define each environment's enrichment API registration, token audience, and Search managed-identity allowlist in IaC. Verify Search-only access and rejection of both directions of cross-app API access, per revision 4 (AD-11). | Engineering | Opening enrichment ingress |
| Confirm the representative corpus license or explicit approval, source version, and local processing fixture. Keep restricted material out of Git and images. | Owner confirms rights; engineering stages the fixture | Public repository or GHCR publication for licensing; E01 handoff for the fixture |

Local scaffolding and offline Bicep validation can start while these items are open. Exact Foundry model choices, inference limits, production corpus/index schema, and end-user authorization are gates for later model deployment or use, indexing, and user exposure.

The [story breakdown](tickets/tickets.toml) separates local validation, Azure rollout, protected PROD delivery, and the E01 fixture. Engineering owns the Azure preflight and GitHub approval investigations; the owner makes the account, spending, approver, and corpus-rights decisions. Record investigation results and approvals in this section before applying them. Use scaffold and fixture checks for E00; product acceptance remains with later epics.

## References

- parent — `_bmad-output/initiative-multimodal-project-knowledge-assistant/initiative-multimodal-project-knowledge-assistant.md`
- architecture spine — `_bmad-output/initiative-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant/arch-spine-multimodal-project-knowledge-assistant.md`

## Notes

- Decision: 2026-12-22 Adopt architecture revision 3's two independently packaged Container Apps per DEV and PROD, independent monorepo packages and delivery workflows, and compatibility inventory without forced paired deployment.
- Decision: 2026-12-22 Architecture revision 4 / AD-11 supersedes revision 3's proxy and app-to-app authentication foundation: provision separate ingress and direct Search-to-enrichment API identity/audience registration in IaC, with Search-only access and denied mutual app API access. Preserve independent packaging/lifecycles and both-digest provenance; no peer HTTP compatibility tests.
- Decision: 2026-12-25 Reuse the acquired Azure subscription and existing GitHub repository, as confirmed by the owner.
- Decision: 2026-12-25 Track local validation and the initial Bicep seed in the first story. DEV extends that seed after Azure preflight. Verify GitHub branch-protection support before the live PR check; this does not gate local work.
- Decision: 2026-12-25 PROD waits for the DEV-tested digest and a verified approval path. Each environment requires only its own spend approval. Corpus clearance gates public publication and E01 handoff independently of private delivery.
- Decision: 2026-12-25 The owner approved the E00 story set and acceptance criteria. The existing deployment and corpus gates still apply.
