---
title: "Multimodal Project Knowledge Assistant — Architecture Spine"
template: arch-spine
label: "Architecture Spine"
version: 1.0.0
architecture_revision: 4
category: delivery
status: final
created: "2026-12-21"
updated: "2026-12-22"
sources:
  - "../initiative-multimodal-project-knowledge-assistant.md"
  - "../tickets/tickets.toml"
  - "../tickets/epic-project-foundation-environment-bootstrap/epic-project-foundation-environment-bootstrap.md"
  - "../tickets/epic-corpus-onboarding-evidence-contract/epic-corpus-onboarding-evidence-contract.md"
  - "../tickets/epic-diagram-understanding-representation/epic-diagram-understanding-representation.md"
  - "../tickets/epic-multimodal-grounded-assistant/epic-multimodal-grounded-assistant.md"
  - "../tickets/epic-evaluation-quality-gates/epic-evaluation-quality-gates.md"
  - "../tickets/epic-foundry-delivery-release-operations/epic-foundry-delivery-release-operations.md"
  - "https://learn.microsoft.com/en-us/azure/container-apps/containers"
  - "https://learn.microsoft.com/en-us/azure/container-apps/ingress-overview"
  - "https://learn.microsoft.com/en-us/azure/container-apps/health-probes"
  - "https://learn.microsoft.com/en-us/azure/search/cognitive-search-custom-skill-web-api"
---

# Multimodal Project Knowledge Assistant — Architecture Spine

## Table of Contents

- [Architecture at a glance](#architecture-at-a-glance)
- [Context and inherited invariants](#context-and-inherited-invariants)
- [Coupling radar](#coupling-radar)
- [Design paradigm and boundaries](#design-paradigm-and-boundaries)
- [AI and probabilistic boundaries](#ai-and-probabilistic-boundaries)
- [Invariants and decisions](#invariants-and-decisions)
- [Consistency conventions](#consistency-conventions)
- [Stack](#stack)
- [Structural seed and operations](#structural-seed-and-operations)
- [Contract index](#contract-index)
- [Capability map](#capability-map)
- [Explicitly deferred decisions](#explicitly-deferred-decisions)
- [Open questions](#open-questions)

## Architecture at a glance

Build a low-cost application with **two separate Azure Container Apps per environment**, each hosting one independently packaged application container. The main Python/FastAPI app serves React/TypeScript, user APIs, and retrieval. The diagram-enrichment app has its own dependencies, Dockerfile, tests, versioned image, build/release workflow, deployment, revisions, rollback, and scaling. Its different development lifecycle justifies this boundary; it is neither an internal module nor a sidecar.

Each app owns its own **FastAPI API boundary** and HTTPS ingress. At indexing time, Search calls the diagram-enrichment API directly. The main API handles user queries and retrieval only. **There is no communication between the Container Apps:** no proxy, HTTP client, callback, queue, or mutual health check. Query-time retrieval reads already-indexed derivatives through Foundry IQ; it never invokes image enrichment or waits for enrichment readiness.

Treat Blob Storage as externally populated authority. Foundry IQ (Azure AI Search) Blob indexers and skillsets index versioned snapshots. FastAPI calls a Foundry IQ knowledge base for query planning, retrieval, and synthesis. Use Microsoft Foundry for model configuration and evaluations. Both containers emit application telemetry to Application Insights; Search/model diagnostics go directly to its linked Log Analytics workspace, without Azure Activity Logs.

Use one personal GitHub repository, GitHub Actions, Bicep modules, and Azure OIDC. Keep DEV and PROD resources separate. Deploy changed services to their own DEV apps and promote each tested image digest to its protected PROD app without rebuilding or redeploying its unchanged peer. A compatibility inventory records both deployed versions and configuration; it is not a shared deployment unit. Each app has its own revisions, replicas, scaling rules, and rollout.

## Context and inherited invariants

This is a greenfield architecture spine for the initiative [Multimodal Project Knowledge Assistant](../initiative-multimodal-project-knowledge-assistant.md).
No application source repository exists in the current workspace. The architecture therefore defines build contracts and platform seams, not brownfield conventions.

The spine inherits the initiative's current-release passable floors: 80% diagram understanding, 90% required evidence retrieval, 80% answer correctness, zero critical unsupported claims, and release provenance for corpus, application, and AI configuration. Claim-status labels and claim-level citation coverage are deferred to a later project phase.

The spine must preserve the current-release invariants: discover before indexing; unresolved HTML links are non-blocking; derivatives are not authoritative; ambiguity and conflicts cause restraint; answers remain within the supplied snapshot; Azure AI Foundry is core; environments remain separate; secrets stay out of Git; GitHub CI/CD validates changes; merges deploy Dev; Production promotion is protected; and release provenance is retained. Visible claim-status labels and per-claim citation requirements are deferred.

The workload is a personal portfolio project with no expected production load. Free or consumption pricing is preferred over availability, throughput, or enterprise network isolation. DEV and PROD are separate resource groups in one Azure subscription. The source repository is hosted under the user's personal GitHub account.

**Revision 4 change authority:** the user requires a separate FastAPI API boundary in the diagram-enrichment app and no communication between the Container Apps. This supersedes revision 3's main-proxy/internal-HTTPS topology, retaining independent packages, apps and lifecycles. Search invokes enrichment directly; only persisted indexed derivatives connect enrichment outcomes to retrieval. Historical AD-4 and AD-9 remain superseded; AD-10 retains independent runtime ownership and AD-11 governs the new API boundaries. Capability ownership, E00→E05 order, evidence invariants, and evaluation floors do not change.

## Coupling radar

Cross-epic seams already visible in the initiative:

- One versioned **Corpus Snapshot** boundary must flow from onboarding through retrieval, evaluation, and release provenance.
- **HTML Page**, **Diagram Asset**, **Diagram Representation**, and **Retrieval Unit** identifiers must remain linkable across ingestion, search, answers, and evaluation.
- **Answer** behavior must preserve the distinction between original evidence and generated derivatives, handle ambiguity and conflicts with restraint, and remain within the selected snapshot.
- Search and storage choices must support original evidence, generated derivatives, source identifiers, and snapshot filtering. Claim-level labels and citations are deferred.
- AI configuration must be versioned in the same Git repository as the application and included in release provenance.
- GitHub CI/CD must be a shared operational rail for all epics, with Dev deployment and protected Production promotion.
- Application requests and dependencies belong in Application Insights; Search and Foundry model resource diagnostics belong in the linked Log Analytics workspace, with separate DEV and PROD destinations.
- E01's skillset calls E02's service-owned FastAPI skill boundary directly using a tested HTTP contract, not host-application imports.
- Release provenance must link both image digests, service/schema compatibility, diagram-generation configuration, and the evaluated indexed derivatives.

The foundation work is added as **E00 — Project foundation and environment bootstrap**. E00 precedes the existing epics and owns the initial repository, infrastructure, identity, environment, and verification rails. E05 later owns the mature release and operations behavior built on those rails.

## Design paradigm and boundaries

Keep the UI/API/retrieval application modular. Diagram enrichment has its own FastAPI API boundary and separate Container App (AD-10/AD-11), with explicit Azure adapters. Neither app calls the other or imports its implementation. Do not add further services, AKS, a message bus, Dapr, or an API gateway for this portfolio workload. The apps may share their low-cost environment within DEV or PROD, but not application revision, replica, or deployment lifecycles. Shared hosting does not establish an application communication path.

### Application and data flows

```mermaid
flowchart TB
    U[Analyst or developer]

    subgraph APP["One Container Apps environment · two independent apps"]
        direction TB
        subgraph MAIN["Main Container App · own revision and scaling"]
            UI["Web UI<br/>query entry · synthesized answer"]
            API["Main FastAPI API boundary<br/>user routes · retrieval only"]
            RET["Knowledge-base retrieval client<br/>snapshot scope · response mapping"]
            CONFIG["Configuration and identity"]
            UI --> API
            API --> RET
            API -. uses .-> CONFIG
        end
        subgraph ENRICH["Diagram-enrichment Container App · own revision and scaling"]
            DAPI["Enrichment FastAPI API boundary<br/>Search authentication · skill contract · limits"]
            DIAGRAM["Diagram enrichment skill<br/>diagram analysis · vision adapter"]
            DCONFIG["Service-owned model configuration and identity client"]
            DAPI --> DIAGRAM
            DAPI -. uses .-> DCONFIG
            DIAGRAM -. uses .-> DCONFIG
        end
    end

    BLOB["Azure Blob Storage<br/>externally supplied snapshot"]
    SEARCH["Foundry IQ knowledge base<br/>managed retrieval + synthesis"]
    INDEXER["Foundry IQ Blob indexer + skillset<br/>snapshot discovery · cracking · enrichment · indexing"]
    MODEL["Microsoft Foundry model deployments<br/>vision: indexing · synthesis: query time"]
    VAULT["Azure Key Vault<br/>secrets where required"]

    U --> UI
    BLOB --> INDEXER
    INDEXER -->|"HTTPS :443 · enrichment :8081 · Search Entra token"| DAPI
    DIAGRAM -->|"indexing-time vision inference"| MODEL
    MODEL -->|"text description + structured fields"| DIAGRAM
    DIAGRAM -->|"correlated results · errors · warnings"| DAPI
    DAPI -->|"Custom Web API skill response"| INDEXER
    INDEXER -->|"cracked text + enriched fields"| SEARCH
    RET -->|"KnowledgeBaseRetrievalClient"| SEARCH
    SEARCH -.->|"configured synthesis model · query time"| MODEL
    CONFIG -. secrets .-> VAULT
    DCONFIG -. secrets where required .-> VAULT
```

### Application telemetry and service diagnostic logs

```mermaid
flowchart TB
    subgraph APP_TELEMETRY["Two Container Apps · independently instrumented services"]
        direction TB
        API_TELEM["Main API · service.name=confagen-main<br/>user requests · retrieval dependency"]
        IQ_TELEM["Knowledge-base retrieval client<br/>dependency spans"]
        VISION_TELEM["Enrichment · service.name=confagen-diagram-enrichment<br/>HTTP requests · per-record outcomes · vision dependencies"]
        MAIN_OTEL["Main OpenTelemetry exporter"]
        SERVICE_OTEL["Service OpenTelemetry exporter"]
        API_TELEM --> MAIN_OTEL
        IQ_TELEM --> MAIN_OTEL
        VISION_TELEM --> SERVICE_OTEL
    end

    IQ["Foundry IQ knowledge base + indexer<br/>Search service diagnostics"]
    MODEL_DIAG["Microsoft Foundry model deployments<br/>vision + synthesis diagnostics"]
    MON["Workspace-based Application Insights<br/>application requests · dependencies"]
    LAW["Linked Log Analytics workspace<br/>app telemetry + service diagnostic tables"]

    MAIN_OTEL -->|"redacted application spans + metrics"| MON
    SERVICE_OTEL -->|"redacted application spans + metrics"| MON
    MON -->|"stores telemetry"| LAW
    IQ -->|"diagnostic setting: OperationLogs"| LAW
    MODEL_DIAG -->|"diagnostic setting: RequestResponse; AzureOpenAIRequestUsage if supported"| LAW
```

| Application diagram component | Responsibility | Owner |
|---|---|---|
| Analyst or developer | Submits questions and reads synthesized answers | User |
| Web UI | Query entry and synthesized answer rendering | E03 |
| Main FastAPI API boundary | User routes, request validation, snapshot scoping, and retrieval response mapping; no enrichment route or client | E03 |
| Enrichment FastAPI API boundary | Direct Search skill endpoint; authentication, transport/input limits, deadlines, batching, correlation and safe responses | E02 |
| Foundry IQ knowledge-base retrieval | Application-side call through Python `KnowledgeBaseRetrievalClient` | E03 |
| Configuration and identity | Each package resolves its own non-secret configuration and identity clients; access Key Vault only where required | E00/E02/E03/E05 |
| Azure Blob Storage | Externally populated authoritative snapshot; lifecycle is outside application scope | External corpus operator |
| Foundry IQ Blob indexer and skillset | Discover, crack, and index snapshot files; configure and invoke the Custom Web API skill; map enrichment outputs to index fields; record processing outcomes | E01 |
| Diagram enrichment HTTP service | Owns Custom Web API skill envelope, semantic validation, correlation, per-record errors/warnings, vision calls, Diagram Representation outputs, and independent package/image lifecycle | E02 |
| Foundry IQ knowledge base | Plan queries, retrieve from the backing index, and synthesize answers | E01/E03 |
| Microsoft Foundry model deployments | Supply the vision-capable deployment used for indexing-time diagram descriptions and the configured deployment used by Foundry IQ for query-time answer synthesis | E02/E03/E05 |
| Azure Key Vault | Store secrets where workload identity is insufficient | E00/E05 |
| Azure Container Apps | Host each image in its own app per environment, with independent revisions, replicas, scaling and rollout | E00/E05 |

The app sends its own request and dependency traces to Application Insights. Foundry IQ and Microsoft Foundry send **resource diagnostic logs** directly to the linked Log Analytics workspace through Azure Monitor diagnostic settings, not through the Application Insights component. No Azure Activity Log export is configured:

| Telemetry source | Collection contract |
|---|---|
| Both HTTP processes and application calls | [Instrument each Python process](https://learn.microsoft.com/en-us/azure/container-apps/observability) with OpenTelemetry for requests, status, duration, failures, and dependencies. Distinguish service name/version and image digest; Container Apps does not auto-instrument Application Insights. |
| Foundry IQ knowledge base, indexer, and skillset | Enable the Search service's [`OperationLogs` diagnostic category](https://learn.microsoft.com/en-us/azure/search/monitor-azure-cognitive-search-data-reference#resource-logs) to the workspace for available query and indexing operations. This is diagnostic logging, **not** the subscription-level Azure Activity Log or the knowledge-base retrieve response's `activity` array. Search `OperationLogs` do not supply a guaranteed model-token ledger. |
| Microsoft Foundry model deployments (vision and synthesis) | Enable [Foundry `RequestResponse` diagnostic logs](https://learn.microsoft.com/en-us/azure/foundry/how-to/diagnostic-logging#per-request-token-usage-in-diagnostic-logs) to the workspace for supported per-request token counts, deployment, status, and latency. If the deployment is Azure OpenAI and the category is available, enable [`AzureOpenAIRequestUsage`](https://learn.microsoft.com/en-us/azure/foundry/how-to/diagnostic-logging#azure-openai-request-usage-logs) for detailed token breakdowns. Do not select `Audit` or `Trace`. |
| Application Insights and Log Analytics | [Workspace-based Application Insights](https://learn.microsoft.com/en-us/azure/azure-monitor/app/create-workspace-resource) receives app instrumentation; its linked workspace stores both app telemetry and the independently routed service diagnostics. |

No Blob Storage, Key Vault, or Container Apps platform diagnostic-log exports are in this baseline. Do not configure Azure Activity Log export or Foundry `Audit` logs. Search's `OperationLogs` category can also contain index/skillset configuration operations; the diagnostic setting cannot exclude individual operations, so filter for query and indexing operations in Log Analytics views if service-configuration events are unwanted. Select only required categories per DEV and PROD resource; review log schemas for sensitive fields (Search operation logs can include query parameters), and avoid sending prompts, image contents, source text, answers, or secrets from the app. Do not treat model diagnostic-log rows as guaranteed one-to-one request records or Search diagnostic logs as a token-usage source. Evaluation run results remain in the Foundry evaluation workflow unless E04 deliberately records a redacted summary.

The user-query path is **React/TypeScript UI → FastAPI API boundary → Python `KnowledgeBaseRetrievalClient` → Foundry IQ knowledge base → backing search index**. FastAPI validates the request, applies the Corpus Snapshot scope, and maps the synthesized answer and references. Foundry IQ plans queries, retrieves indexed source text and diagram descriptions, and synthesizes answers. E03 remains unchanged: no live image enrichment or separate application answer composer.

The indexing path is **externally populated Blob Storage → Foundry IQ Blob indexer/skillset → enrichment FastAPI API boundary → Diagram enrichment skill → Foundry vision model → enrichment skill response → indexer → Search index**. E01 owns discovery, skill URI/audience and context/input/output mappings, and processing outcomes. E02 owns its FastAPI API boundary and analysis implementation. The main Container App does not participate in indexing. Original files remain authoritative; claim labels and per-claim citation enforcement remain deferred. The main app later reads persisted derivatives through Foundry IQ, not through the enrichment app.

### HTTP seam and security

The enrichment app's own FastAPI API boundary owns the [Custom Web API skill contract](https://learn.microsoft.com/en-us/azure/search/cognitive-search-custom-skill-web-api), published schema/fixtures, Search authentication, transport limits, deadlines and HTTP telemetry. It dispatches accepted records to its local Diagram enrichment skill and responds directly to the indexer. The main app has no skill route, proxy, enrichment client, service URL or enrichment permission. Neither package imports the other's implementation; persisted evidence contracts are schemas/fixtures, not a shared host runtime.

| Boundary | Binding contract |
|---|---|
| Ingress and routing | Main HTTPS ingress targets port `8080` for user/retrieval routes. Enrichment has separate external HTTPS ingress targeting port `8081` and `POST /v1/enrich`; configure the skillset URI to this endpoint directly. In the baseline public-access environment this makes the endpoint reachable by managed Search, not anonymously authorized. Disable insecure ingress. Internal-only app ingress cannot serve this baseline Search caller; do not route through main. Probes expose minimal local status only. |
| Indexer → enrichment authentication | Search managed identity obtains an Entra token using skillset `authResourceId` for the enrichment API audience. Enrichment FastAPI validates signature, issuer, tenant, audience, expiry, application permission and the environment's allowlisted Search principal using an established authentication library. Reject anonymous, browser/user and main-app identity access to the skill endpoint. E00 supplies registration/roles; E01 configures URI/audience; E02 enforces authentication before processing. Main user-query authorization is separate. |
| No app-to-app communication | Configure no mutual API routes, clients, URLs, credentials, permissions, callbacks, queues or health checks. Neither app invokes the other. Deny main's workload identity access to enrichment and enrichment's identity access to main's API. Do not grant cross-app roles. Verify absent calls in source/configuration and rejected application identities in endpoint tests. Shared environment reachability is not a security guarantee of packet-level isolation. |
| Service → Foundry | Only the enrichment app's model adapter makes indexing-time vision calls, using its own least-privilege managed identity and configured deployment. Key Vault-backed API credentials are fallback only. Main's distinct workload identity owns retrieval, not enrichment or vision permission. Keep workload identities distinct from GitHub deployment identities; never attach both workload identities to both apps. No credential appears in image, schema, response, or telemetry. |
| Batch correlation | JSON `values` request envelope with unique `recordId` and `data`. Return exactly one result per input, preserving `recordId`; response order is irrelevant. Each result includes `data`, `errors`, and `warnings` (arrays or null). Snapshot and source-asset identifiers survive in the E02 data contract. Never correlate by array position or treat `recordId` as a globally unique asset ID. |
| Error ownership | Enrichment FastAPI returns HTTP 200 for a valid batch with per-record unreadable/ambiguous/invalid-image/model-failure outcomes; successful records survive sibling failures. Whole-envelope/auth/size errors use 400/401/403/413; overload or unavailable service uses 429/503. Return bounded safe messages directly to Search. The generic error envelope applies to whole-request failures, not skill result records. E01 records terminal indexing outcomes for every file. |
| Retry and cancellation | Search retries 429/502/503 twice; allow for repeated model spend and at-least-once delivery. No main-app attempt or retry exists. Enrichment uses at most one transient model retry with jitter/Retry-After inside its remaining deadline; configure SDK/transport retries so they cannot multiply this limit. No retries for auth, invalid input, or schema mismatch. Cancellation stops new record/model work. No durable queue or exactly-once promise. |
| Repeatability | Requests are side-effect-free with respect to authoritative assets and index writes; only the indexer commits outputs. Derivative lineage includes snapshot, asset identity/content hash, service image, prompt/model config, and schema version. E01/E02 define deterministic derivative keys to avoid duplicate indexed records on rerun; inference itself need not be byte-identical. |
| Input safety | Treat image/text fields as untrusted. Bound decoded bytes, pixels, output size, and model tokens before inference. No arbitrary URL fetches: use image bytes from the skill or explicitly allowlisted snapshot Blob references with least-privilege access. Prompts cannot choose credentials, destinations, or write targets. |
| API/schema compatibility | Version route major (`v1`) separately from service release and representation schema. Additive optional fields may remain within a major; incompatible skill changes require a new major and coordinated E01 skillset mappings, not a main HTTP-client change. Validate indexed output compatibility separately with E03's persisted retrieval contract. Never silently coerce old indexed derivatives. |
| Independent runtime | Each app owns its API boundary, identity, ingress, capacity, probes, revision, rollout and rollback. Neither app depends on the other's runtime or URL. Service releases do not restart or deploy the other app. Shared environment changes remain coordinated infrastructure work, not coupled application releases. |

### Bounded indexing defaults

Retain conservative initial settings for the direct Search→enrichment HTTPS request. They remain configurable and require E00/E01/E02 validation before first indexing. These are project defaults, not provider limits or throughput guarantees; validate authentication, ingress and enrichment cold starts within the end-to-end budget. Main-app latency and startup are outside this indexing path.

| Control | Initial setting / rule |
|---|---|
| Skill batching | `batchSize=1`, `degreeOfParallelism=1`; explicitly override Search's large defaults. E01 may increase only after direct skill capacity/deadline/quota tests. |
| Outer deadline | Skill `timeout=PT120S`; enrichment FastAPI handler budget at most 110 s, containing its 90 s analysis/model budget. Leave margin for direct HTTPS/authentication/ingress; no main handler or proxy budget exists. |
| Service/model budget | At most 90 s total service processing, including queueing and retries; each model attempt is at most 35 s. The single permitted retry must fit the remaining total budget. Finish with per-record errors where possible; use 503 for batch-level unavailability before a response can be formed. |
| Payload ceilings | Enrichment FastAPI accepts at most 10 MiB JSON request and emits at most 1 MiB JSON response; decoded image at most 6 MiB and 20 megapixels per record. Lower model limits prevail; validate before decoding/allocating large buffers. E02 pins formats and max output tokens. |
| Work admission | One active enrichment batch/model call per enrichment replica; bounded waiting within the deadline, otherwise 429. Bound enrichment request admission and model connections locally. Main has no enrichment admission, outbound connection or model loading. |
| Cold starts | Include enrichment startup, authentication, ingress and model/network latency in measured skill latency. A first cold request can fail/retry; no zero-cold-start guarantee. Verify Search indexing while main is stopped, and main retrieval while enrichment is stopped. |

Search permits a skill timeout up to 230 s; Container Apps HTTP ingress has a 240 s timeout. The shorter project budgets leave transport margin. Tune the complete chain together rather than raising one timeout independently.

## AI and probabilistic boundaries

Use Foundry IQ knowledge-base retrieval for managed query planning, evidence retrieval, and answer synthesis. Use Microsoft Foundry for model deployment/configuration and evaluation workflow. Keep model deployment names and model versions in environment configuration, not source-code constants.

The knowledge-base retrieval request must be scoped to the selected Corpus Snapshot before synthesis. The SDK response supplies synthesized answer content and retrieval references; application code maps and validates that response. The application does not run a separate answer-composition model call.

| Probabilistic operation | Deterministic guardrail | Fallback |
|---|---|---|
| Diagram description or extraction | Preserve original Diagram Asset and mark generated data as derivative | Record unreadable or ambiguous result |
| Query embedding | Store embedding model identity in index/release metadata | Keyword-only retrieval |
| Query planning, retrieval, and answer synthesis | Enforce snapshot scope in the retrieval configuration/request; validate response and returned references | Return the service's insufficient-evidence result or a controlled error |
| Evaluation judge | Keep the labeled set and thresholds in Git; treat judge scores as quality signals | Manual review of failed cases |

Every retrieval/synthesis request must carry a bounded request budget and emit redacted trace metadata. The initial release delegates query planning and synthesis to Foundry IQ and does not add an application-controlled agent loop. Claim-status labels and claim-level citation enforcement are deferred to a later phase.

## Invariants and decisions

### AD-1 — Portfolio-scale serverless hosting [ADOPTED]

- **Binds:** E00, E01, E02, E03, E04, E05
- **Prevents:** AKS, dedicated compute, always-on workers, and service proliferation beyond the justified enrichment boundary.
- **Rule:** Deploy the application to Azure Container Apps using the default workload-profiles environment and a Consumption profile. Configure scale-to-zero where the application supports it.
- **Why:** Container Apps has a consumption model and monthly free grants, which fit an intermittently used portfolio application.

This preserves separate environments; evidence behavior and current-release quality floors are governed by the retrieval and evaluation decisions below.

**Revision 3 qualification:** the anti-service-proliferation rule permits the independently packaged enrichment app in AD-10. Both apps use Consumption with separately configured scale rules; they may share their environment, not replica or release lifecycles.

### AD-2 — Separate resource groups for environment isolation [ADOPTED]

- **Binds:** E00 and E05
- **Prevents:** DEV and PROD sharing mutable application, data, search, or Foundry resources.
- **Rule:** Provision `rg-confagen-dev` and `rg-confagen-prod` in the same subscription, with separate Container Apps environments, applications, storage accounts, search services, Foundry projects, Key Vaults, and monitoring resources.
- **Why:** Separate resource groups meet the portfolio boundary without paying for separate subscriptions.

The deployment pipeline must never use DEV resource identifiers for a PROD deployment. This preserves environment separation (INV-10).

### AD-3 — GitHub Actions with Azure OIDC [ADOPTED]

- **Binds:** E00 and E05
- **Prevents:** Long-lived Azure credentials in GitHub secrets and broad shared deployment identities.
- **Rule:** Use one user-assigned managed identity per environment with a federated credential scoped to the personal GitHub repository and workflow environment. Store only non-secret identifiers such as tenant, subscription, client, and resource-group names in GitHub variables.
- **Why:** Microsoft Entra workload identity federation exchanges short-lived GitHub tokens for Azure access tokens.

The deployment identity receives only the roles needed for its environment. Application workloads use managed identity where supported and Key Vault for the small set of secrets that cannot use workload identity.

### AD-4 — Single modular application container [SUPERSEDED by AD-9]

- **Binds:** E00 through E05
- **Prevents:** Incompatible API, UI, and shared-domain implementations across separate deployables.
- **Rule:** Build the React/TypeScript UI into static assets served by the Python/FastAPI container. Keep the API boundary, indexing-time Diagram enrichment skill, and knowledge-base retrieval/response mapping as separate application modules. Foundry IQ's Blob indexer and skillset, not an app ingestion worker, discover and index the corpus; the indexer's Custom Web API skill calls the FastAPI route, which dispatches to the internal Diagram enrichment skill.
- **Why:** One deployable minimizes cost and operational work while retaining clear module seams for the portfolio demonstration.

**Historical decision, no longer binding:** initially adopted on 2026-12-22 and reconciled into E02's internal-module wording. The user's subsequent lifecycle requirement supersedes this rule with AD-9. Retain the single main UI/API/retrieval container, but remove diagram enrichment from that image/package. Do not interpret the old rule as current implementation guidance.

### AD-5 — Foundry IQ knowledge-base retrieval and synthesis [ADOPTED]

- **Binds:** E01, E02, E03, E04, E05
- **Prevents:** Child epics choosing incompatible retrieval paths, adding a redundant application-level answer composer, or treating generated descriptions as the only evidence.
- **Rule:** E03 calls a Foundry IQ knowledge base from Python with `KnowledgeBaseRetrievalClient`. The knowledge base owns query planning, retrieval, and answer synthesis. Scope every request to the selected Corpus Snapshot and preserve source identifiers and derivative status in indexed records. Do not add a separate application Foundry/model adapter for answer generation.
- **Why:** One managed retrieval-and-synthesis call avoids duplicate orchestration while returning evidence references for deterministic response mapping.

DEV uses the Free tier when its 50 MB and feature limits fit the corpus. PROD uses the smallest supported paid tier only when a separate PROD service is required. Confirm knowledge-base synthesis support and the chosen API contract against current service/SDK availability before implementation.

### AD-6 — Versioned Blob Storage is the corpus authority [ADOPTED]

- **Binds:** E01, E02, E03, E04, E05
- **Prevents:** Search derivatives becoming the authoritative corpus or release provenance losing the original snapshot.
- **Rule:** Treat original supplied files in Azure Blob Storage as an external input. The application does not upload, publish, or manage their storage lifecycle. Foundry IQ indexes the supplied snapshot, and every indexed item carries its Corpus Snapshot version. Store release manifests with application release artifacts.
- **Why:** Blob Storage is the supplied source boundary; snapshot publication and retention are owned externally.

### AD-7 — Foundry configuration is versioned and evaluated [ADOPTED]

- **Binds:** E00, E01, E02, E03, E04, E05
- **Prevents:** Knowledge-base or model configuration changes bypassing evaluation and release provenance.
- **Rule:** Version knowledge-base/model settings, diagram prompts, skill/schema mappings, evaluator settings, and dataset versions in the same repository. Record both image digests/source revisions and effective corpus, derivative generation, AI configuration, and evaluation provenance in a compatibility inventory and per-app release records. This inventory documents tested combinations; it must not require both apps to deploy together. Keep secrets out of Git.
- **Why:** The initiative requires traceability and zero critical unsupported claims.

### AD-8 — Separate app telemetry from service diagnostics [ADOPTED]

- **Binds:** E00, E01, E02, E03, E05
- **Prevents:** Treating knowledge-base response `activity` as the diagnostic-log stream, implying that Foundry IQ or model deployments send logs to Application Insights, or confusing Azure Activity Logs with resource diagnostics.
- **Rule:** Instrument both FastAPI boundaries with distinct OpenTelemetry `service.name` and image/service versions. Main records user requests and retrieval dependencies; enrichment records direct skill requests, per-record outcomes, model latency/retries and vision dependencies. Preserve incoming trace context where supplied, otherwise start an enrichment trace; propagate locally to its model dependency. No main→enrichment span exists. Route application telemetry to Application Insights. Route Search `OperationLogs` and supported Foundry model `RequestResponse` diagnostics (plus available `AzureOpenAIRequestUsage`) directly to the linked workspace. Exclude Azure Activity Log export and Foundry `Audit`/`Trace`; do not promise complete request/token accounting from resource logs.
- **Why:** Application spans and service-side operations have different producers and collection paths; both are needed without conflating the two.

Accept incoming trace context only as observability metadata, never authorization. Generate a request ID when none exists; preserve record IDs and opaque snapshot/asset correlation without logging source content. Service diagnostics may not support end-to-end trace joins; use deployment/time metadata where available rather than promising universal correlation.

### AD-9 — Independent enrichment lifecycle, colocated runtime [SUPERSEDED by AD-10]

- **Binds:** E00, E01, E02, E04, E05; E03 consumes indexed outputs only.
- **Prevents:** Host-app imports, coupled dependency/build releases, assumed per-container ingress, untested image combinations, and claims of independent runtime scaling/deployment.
- **Rule:** Package diagram enrichment as a separate HTTP service with its own dependencies/lockfile, Dockerfile, tests, versioned image and build/release workflow. Main owns only its HTTP proxy/client. The service owns the Custom Web API skill and Diagram Representation semantics. Initially deploy exactly these two containers in one Container App per environment, pinned by tested pair manifest; use the HTTP seam and operational contracts in this spine.
- **Why:** Diagram enrichment has a different development lifecycle. Colocation meets the current low-cost runtime scope while retaining a later separate-app migration path.

**Historical revision 2 decision, no longer binding:** this rule originally required a new shared revision for any image change and deferred separate-app runtime deployment. The user's subsequent two-Container-App requirement supersedes colocation and pair deployment; retain the independent packaging and versioned HTTP contract only.

### AD-10 — Two Container Apps with independent runtime lifecycles [ADOPTED]

- **Binds:** E00, E01, E02, E04, E05; E03 consumes indexed outputs only.
- **Prevents:** Sidecar colocation, shared revision/replica lifecycles, forced pair releases, and deferral of independent deployment/scaling.
- **Rule:** Deploy main and diagram enrichment as two separately named Container Apps in each environment, each with one application image, its own workload identity, probes, resources, scaling rules, revisions, deployment/promotion and rollback. Keep separate package locks, Dockerfiles, tests, versions and image workflows. Sharing the environment does not permit app-to-app communication; AD-11 governs separate API boundaries and direct Search invocation.
- **Why:** The services have different development lifecycles and must support different runtime scaling now.

A service release within supported skill/index schemas must build, deploy, promote, and roll back without rebuilding, redeploying, restarting, or changing the other app's revision. Compatibility gates apply to Search skill mappings and persisted indexed generations, not an app-to-app HTTP contract. Breaking data contracts require staged expand/contract rollout with an overlap period.

**Historical revision 3 routing, superseded by AD-11:** AD-10 originally retained a main skill proxy calling enrichment over internal HTTPS. That routing and its cross-app identity grants are no longer binding. Independent apps and lifecycles remain binding.

### AD-11 — Separate FastAPI boundaries without app communication [ADOPTED]

- **Binds:** E00, E01, E02, E03, E04, E05.
- **Prevents:** Main-app skill proxy/client, mutual API calls, callbacks, queues, cross-app identity grants and readiness dependencies.
- **Rule:** Main owns only user/retrieval FastAPI routes. Enrichment owns its own FastAPI API boundary, authenticating the Search indexer and serving the versioned skill endpoint directly. Configure the skill URI and audience for enrichment, not main. Neither app calls the other or carries the other's URL/credentials/permissions. Keep distinct workload identities; authorize Search, not main, on enrichment. Only persisted Search derivatives feed main retrieval.
- **Why:** The apps must operate independently with no communication between their runtimes.

**Invariant/OKR check:** AD-1–AD-3, AD-5–AD-8 and AD-10/AD-11 preserve snapshot authority, environment isolation, protected credentials, validated DEV/PROD delivery, and complete provenance. AD-4/AD-9 and revision 3's proxy routing are historical only. Skill/index compatibility gates retain ≥80% diagram understanding, ≥90% required evidence retrieval, ≥80% answer correctness, and zero critical unsupported claims. Every supplied file still requires an outcome; broken HTML links remain non-blocking. Good/Excellent bands remain unset where inherited; no architectural choice claims measured quality before E04 runs.

## Consistency conventions

| Concern | Convention |
|---|---|
| Repository | One public repository under the personal GitHub account, subject to corpus licensing confirmation. |
| Branching | Pull requests into `main`; no direct pushes to `main` once the foundation workflow is active. |
| Environments | Lowercase `dev` and `prod` in GitHub and Azure naming. |
| Azure names | `confagen-<env>-<component>` where globally unique names require a short suffix. |
| Resource groups | `rg-confagen-dev` and `rg-confagen-prod`. |
| Tags | `project=confagen`, `environment=<env>`, `owner=personal`, `managedBy=bicep`, `costCenter=portfolio`. |
| Identifiers | Stable lowercase `snake_case` or UUID identifiers inside domain records; do not use display names as foreign keys. |
| Time | UTC ISO 8601 timestamps with timezone. |
| Snapshots | Immutable logical version identifier supplied by the corpus operator; every derived record carries it. |
| Errors | JSON error envelope with stable `code`, human-readable `message`, `request_id`, and optional safe `details`. |
| Logging | Redact prompts, source content, credential tokens, and secrets from app spans/logs; keep numeric token-usage counts where available in selected model diagnostics. Filter Search `OperationLogs` views to query/indexing operations because that category can also contain configuration operations. |
| Configuration | Non-secret configuration in Bicep parameters or environment configuration; secrets in Key Vault or workload identity. |
| Evidence | Original evidence and generated derivatives have distinct record types and source identifiers. Claim-level citation behavior is deferred. |
| Release | Separate immutable main/enrichment image tags and per-app release records; deploy tested digests independently, never `latest`. Record skill mappings and indexed-generation compatibility without paired deployment. |
| HTTP contract | Enrichment-owned versioned skill schema/fixtures under `contracts/diagram-enrichment/`; Search is its caller. Main has no enrichment HTTP client or mutual imports. |

## Stack

The following choices are architecture-level technologies. Exact package, action, SDK, API, and model versions are pinned in the foundation implementation and refreshed deliberately.

| Layer | Technology | Selection |
|---|---|---|
| Source control | GitHub repository under the personal account | Single repository for application, infrastructure, workflows, evaluation data, and documentation |
| CI/CD | GitHub Actions | PR validation, Dev deployment on merge, protected Prod promotion |
| Cloud authentication | [Microsoft Entra workload identity federation](https://learn.microsoft.com/en-us/entra/workload-id/workload-identity-federation) | OIDC from GitHub Actions to environment-specific user-assigned identities |
| Infrastructure | [Azure Bicep modules](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/modules) | Local reusable modules, environment parameter files, what-if validation |
| Runtime | Python + FastAPI in separate packages | Main API/retrieval and enrichment HTTP service; isolated dependency locks and test harnesses |
| UI | React + TypeScript | Portfolio-friendly client and synthesized-answer presentation |
| Hosting | [Azure Container Apps](https://learn.microsoft.com/en-us/azure/container-apps/containers), Consumption profile | Two separate apps per environment, each with one application container and independent revisions/deployment/scaling |
| Diagram enrichment | Independent FastAPI API boundary, local Diagram enrichment skill and Foundry vision adapter | Index-time only, invoked directly by authenticated Search; independently built/versioned image |
| Image registry | GitHub Container Registry | Two image repositories/packages with independent releases and pinned digests; public only after licensing checks |
| Original corpus | Azure Blob Storage, standard LRS | Externally supplied versioned source assets; storage lifecycle is out of scope |
| Knowledge retrieval and synthesis | [Foundry IQ knowledge bases](https://learn.microsoft.com/en-us/azure/search/agentic-retrieval-how-to-retrieve) with Python `KnowledgeBaseRetrievalClient`; Free in DEV where feasible | Managed query planning, retrieval, and answer synthesis; snapshot-scoped requests |
| Model and evaluation platform | [Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/what-is-foundry) | Model deployment/configuration and evaluation workflow; no separate application answer-model adapter |
| Secrets | Azure Key Vault Standard | Small secret set and fallback storage for credentials unsupported by managed identity |
| Telemetry | Python OpenTelemetry instrumentation with [workspace-based Application Insights](https://learn.microsoft.com/en-us/azure/azure-monitor/app/create-workspace-resource), plus selected Search and Foundry model diagnostic settings to the linked Log Analytics workspace in each environment | App request/dependency spans and metrics; Search `OperationLogs`; Foundry model `RequestResponse` and available `AzureOpenAIRequestUsage`; no Azure Activity Log export; E04 evaluation results tracked separately (AD-8) |
| Identity for users | Deferred to E03/E05 | Do not expose beyond the portfolio boundary before access rules are settled |

Verified platform facts used in these selections: [Azure AI Search](https://learn.microsoft.com/en-us/azure/search/search-sku-tier) has a Free tier with limited capacity and one free service per subscription; [Container Apps Consumption](https://learn.microsoft.com/en-us/azure/container-apps/billing) supports scale-to-zero and monthly free grants; [GitHub Actions supports Azure OIDC](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-azure) and protected environments; workspace-based Application Insights is the current resource model; and Microsoft Foundry usage is billed through its underlying services and model deployments.

Revision 4 platform checks: [external ingress](https://learn.microsoft.com/en-us/azure/container-apps/ingress-overview) publishes the enrichment app beyond the Container Apps environment for direct Search access; internal-only ingress would not serve this baseline caller. Each app has its own ingress and probes. HTTPS ingress has a 240 s request timeout. [Custom skills](https://learn.microsoft.com/en-us/azure/search/cognitive-search-custom-skill-web-api) call an HTTPS `uri` and obtain managed-identity tokens for the `authResourceId` recipient. Enrichment must validate that audience and authorize Search. Public reachability does not imply anonymous authorization.

## Structural seed and operations

### Environment topology

```mermaid
flowchart TB
    GH[Personal GitHub repository] --> PR[Pull request validation]
    PR --> MAIN[main]
    MAIN --> DEV[GitHub dev environment]
    DEV --> RGDEV[rg-confagen-dev]
    RGDEV --> ACADEV["Main Container App DEV<br/>own digest / revision / scaling"]
    RGDEV --> ENRICHDEV["Enrichment Container App DEV<br/>own digest / revision / scaling"]
    RGDEV --> BLOBDEV[Blob DEV]
    RGDEV --> SEARCHDEV[AI Search DEV]
    SEARCHDEV -->|"direct HTTPS skill · Search Entra token"| ENRICHDEV
    RGDEV --> FDEV[Foundry DEV]
    RGDEV --> KVDEV[Key Vault DEV]
    RGDEV --> MONDEV[App Insights DEV]
    RGDEV --> LAWDEV[Log Analytics DEV]
    ACADEV -. app telemetry .-> MONDEV
    ENRICHDEV -. app telemetry .-> MONDEV
    MONDEV --> LAWDEV
    SEARCHDEV -. OperationLogs .-> LAWDEV
    FDEV -. supported model diagnostics .-> LAWDEV
    DEV --> SMOKE[DEV smoke tests]
    SMOKE --> PROD[Protected GitHub prod environment]
    PROD --> RGPROD[rg-confagen-prod]
    RGPROD --> ACAPROD["Main Container App PROD<br/>independent protected promotion"]
    RGPROD --> ENRICHPROD["Enrichment Container App PROD<br/>independent protected promotion"]
    RGPROD --> BLOBPROD[Blob PROD]
    RGPROD --> SEARCHPROD[AI Search PROD]
    SEARCHPROD -->|"direct HTTPS skill · Search Entra token"| ENRICHPROD
    RGPROD --> FPROD[Foundry PROD]
    RGPROD --> KVPROD[Key Vault PROD]
    RGPROD --> MONPROD[App Insights PROD]
    RGPROD --> LAWPROD[Log Analytics PROD]
    ACAPROD -. app telemetry .-> MONPROD
    ENRICHPROD -. app telemetry .-> MONPROD
    MONPROD --> LAWPROD
    SEARCHPROD -. OperationLogs .-> LAWPROD
    FPROD -. supported model diagnostics .-> LAWPROD
```

### Minimal repository seed

```text
/
├── apps/main/
│   ├── src/
│   │   ├── api/                 # main FastAPI boundary: user/retrieval routes only
│   │   ├── domain/
│   │   └── retrieval/
│   ├── web/                     # React/TypeScript; built into main image
│   ├── tests/
│   ├── pyproject.toml
│   ├── uv.lock
│   ├── package.json
│   └── Dockerfile
├── services/diagram-enrichment/
│   ├── src/diagram_enrichment/
│   │   ├── api/                 # own FastAPI boundary: Search auth + skill route
│   │   ├── skill/               # diagram analysis and result mapping
│   │   └── vision/              # Foundry model adapter
│   ├── tests/
│   ├── pyproject.toml
│   ├── uv.lock
│   └── Dockerfile
├── contracts/diagram-enrichment/ # service-owned schema + consumer fixtures
├── tests/integration/           # Search skill + persisted-index contracts; no app calls
├── releases/                    # per-app releases + compatibility inventory
├── evals/
├── infra/
│   ├── main.bicep
│   ├── modules/
│   └── environments/
├── .github/workflows/           # independent per-app build/deploy/promote
├── docs/
└── README.md
```

### Operational envelope

- Scale each app to zero independently when idle. Configure separate HTTP scale rules, concurrency targets, minimum/maximum replicas, and resource allocations; no replica contains both application containers.
- Retain the conservative initial allocation of 0.25 vCPU/0.5 GiB per app and maximum one replica **per app** until E00/E02 measure memory, startup and representative workloads. These are tunable initial cost controls, not a shared cap; either app can later change capacity without changing its peer. Do not claim a throughput or availability SLO.
- Define startup, liveness, and readiness probes for each app on its own container port. Liveness checks only local process health, not Foundry or the other app. Readiness checks local configuration/contract readiness, not a billable model call. Main boots and serves retrieval while enrichment is unavailable; enrichment returns bounded skill 503/429 failures directly to Search. Never assume deployment/start order.
- An enrichment crash, cold start or failed rollout must not fail main readiness or restart/redeploy main. Test query availability during enrichment failure, independent revision changes and scale-from-zero, concurrent query/indexing, authentication, and overload. Shared environment/platform failures remain possible; separate apps do not promise complete infrastructure failure isolation.
- Use one low-cost Container Apps environment per resource group.
- Keep corpus snapshots small and document the external storage contract. Blob placement and lifecycle are outside this application's scope.
- Set an Azure budget and cost alert before deploying Foundry model usage.
- Set an Application Insights/Log Analytics daily cap and sample verbose app telemetry. Budget for Search/model diagnostic ingestion separately; verify category availability per deployed resource.
- Require a manual approval for the protected PROD environment. The solo owner may self-approve until a second reviewer is available.
- Use bounded Foundry IQ retrieval/synthesis requests and limited retrieved evidence; no application-controlled autonomous loop.
- Run PR checks for each changed package: Python/TypeScript, isolated unit tests, independent image builds and dependency/security checks. Run Search→enrichment skill/auth/schema tests, persisted-index→retrieval contract tests, Bicep lint/build and evaluation smoke checks. Verify no app-to-app route/client/configuration or permission exists. Shared persisted-schema changes trigger affected checks, not automatic deployment of both apps.
- Run deployment what-if before applying Bicep.
- Promote each app's exact tested digest to PROD without rebuilding or redeploying the unchanged app; retain release inventory and evidence. Validate actual PROD skill mappings, persisted-index schema and accepted generation, not peer HTTP compatibility.
- Smoke-test each health endpoint independently; authorized Search→enrichment calls; rejected anonymous, user and main identities; per-record mixed outcomes; and main snapshot-scoped retrieval/reference mapping. Test indexing with main stopped and retrieval against an accepted generation with enrichment stopped. Verify each app's independent spans and Search/model diagnostics without requiring response `activity`.

### Independent app release and rollback

| Stage | Contract and owner |
|---|---|
| Independent build/release | E00 seeds separate main/enrichment workflow paths and image packages; E02 owns service tests and release compatibility; E05 operates the release process. A change to one package need not rebuild the other. Publishing an image does not deploy it. |
| Compose candidate | E05 records the changed app's immutable image digest, source/release version, API/schema/configuration/IaC revision, corpus and indexed generation, AI/prompt/model settings and evaluation evidence. A compatibility inventory identifies the actual peer digest and supported contracts. Record environment bindings, app revision and credential/identity references separately without secret values. The inventory is evidence, not a command to deploy both apps. |
| One-app update | Test changed enrichment through its own FastAPI boundary with Search-compatible authenticated requests, schema/size/mixed-failure/deadline/overload/cold-start cases. Test main against accepted persisted index fixtures/generations, not the enrichment API. Deploy only the changed app; assert the other revision is unchanged. |
| Evaluation triggers | Every candidate runs contract/integration and evaluation smoke checks. Any enrichment executable/dependency/prompt/model/schema/skillset/index-mapping/corpus change requires representative re-enrichment and full downstream E04 gates. Retrieval/synthesis changes require full affected retrieval/answer gates. Reuse unchanged extraction evidence only with identical recorded generation inputs and an explicit E04 rationale. |
| Promotion | A merge deploys each changed service to its own DEV app. Each service has a separately invocable protected PROD promotion validating actual skill mappings, persisted schema and indexed-generation compatibility. Before capabilities exist, E00 uses scaffold/fixture smoke gates only, not product acceptance. Once implemented, require affected E04 floors (80% diagrams, 90% retrieval, 80% correctness, zero critical unsupported claims), DEV evidence and approval. Promote that service's tested digest without rebuilding or updating the other app. |
| Derivative compatibility | Updating service code does not retroactively regenerate indexed descriptions. Retain generation provenance per derivative/index generation. If behavior/schema changes, E01/E02 produce a separately versioned index generation and evaluate it before cutover; do not overwrite the accepted generation blindly or serve mixed incompatible schemas. |
| Rollback | Restore only the affected app's accepted digest/revision and configuration after checking skill mappings, persisted schema and indexed-generation compatibility. Do not restart or redeploy the other app. Keep supported schema overlap for rollback. Code rollback does not undo indexing or Blob changes: restore or cut over the separately validated index-generation reference when required. Revalidate with current credentials; never restore revoked credentials or superseded cross-app API grants. |
| Serialization | Use deployment concurrency per app and environment. Service workflows may not write the other's Container App resource. Shared environment/IaC changes are separately serialized and reviewed. Recheck skill/index compatibility before promotion and after deployment; serialize incompatible data-contract transitions without lockstep routine releases. Retain accepted images, records, evaluation evidence and index generations for the E05 rollback window. |

### Core-entity relationships

```mermaid
erDiagram
    CORPUS_SNAPSHOT ||--o{ HTML_PAGE : contains
    CORPUS_SNAPSHOT ||--o{ DIAGRAM_ASSET : contains
    HTML_PAGE ||--o{ ASSET_REFERENCE : references
    DIAGRAM_ASSET ||--o{ DIAGRAM_REPRESENTATION : produces
    CORPUS_SNAPSHOT ||--o{ RETRIEVAL_UNIT : scopes
    RETRIEVAL_UNIT }o--|| HTML_PAGE : cites
    RETRIEVAL_UNIT }o--|| DIAGRAM_ASSET : cites
    RETRIEVAL_UNIT }o--|| DIAGRAM_REPRESENTATION : derives
    EVALUATION_CASE }o--|| CORPUS_SNAPSHOT : evaluates
```

## Contract index

| Contract | Status | Owning epic | Canonical path |
|---|---|---|---|
| Corpus Snapshot and processing outcome | Planned | E01 | E01 `arch-epic` contract |
| Diagram Representation | Planned | E02 | E02 `arch-epic` contract |
| Retrieval Unit and synthesized Answer | Planned | E03 | E03 `arch-epic` contract |
| Evaluation Case and quality thresholds | Planned | E04 | E04 `arch-epic` contract |
| Per-app Release Artifact, compatibility inventory and derivative provenance | Planned; spine rules binding | E05 with E04 evidence | E05 `arch-epic` contract; `releases/` or retained CI artifacts |
| Environment configuration and deployment inputs | Foundation seed | E00 | `infra/` and `.github/workflows/` in the application repository |
| Custom Web API skill envelope, versioned HTTP schema, Diagram Representation outputs | Planned; spine seam binding | E02; E01 consumes/configures skillset | E02 `arch-epic` contract; future `contracts/diagram-enrichment/` and `services/diagram-enrichment/` |
| Enrichment FastAPI API boundary, direct Search authentication and ingress | Planned; spine seam binding | E02 with E00 identity/hosting and E01 indexer settings | Future `services/diagram-enrichment/src/diagram_enrichment/api/`; E02 `arch-epic` contract |
| Direct skill/index compatibility, absent app communication and independent lifecycle fixtures | Planned | E00 seed; E02 contract; E04/E05 verification | Future `tests/integration/`, service-owned contract fixtures, release evidence |

## Capability map

| Epic | Capability or foundation responsibility | Module/service location | Governing decisions |
|---|---|---|---|
| E00 | Repository, independent FastAPI scaffolds/build rails, distinct workload identities, two-app ingress/IaC, DEV/PROD and telemetry destinations | `apps/main/`, `services/diagram-enrichment/`, `.github/`, `infra/`, per-environment resources | AD-1, AD-2, AD-3, AD-8, AD-10, AD-11 |
| E01 | Corpus discovery, direct enrichment skill URI/audience/mappings, outcomes and index generations | Foundry IQ Blob indexer/skillset; Blob input; knowledge-base source | AD-5, AD-6, AD-7, AD-8, AD-10, AD-11 |
| E02 | Diagram understanding and own FastAPI API boundary, direct Search auth, skill schema and vision adapter | `services/diagram-enrichment/`, `contracts/diagram-enrichment/`, vision deployment, derivatives; no main API code | AD-5, AD-6, AD-7, AD-8, AD-10, AD-11 |
| E03 | Cross-modal retrieval and synthesized answers; no enrichment client/routes/permission or readiness dependency | `apps/main/src/retrieval/` using `KnowledgeBaseRetrievalClient`, `apps/main/src/api/`, React UI; Foundry IQ synthesis | AD-5, AD-7, AD-8, AD-10, AD-11 |
| E04 | Evaluation, direct skill/index contracts, absent app communication, independent operation and generation provenance | `evals/`, Foundry evaluations, GitHub Actions; excludes claim labels/citation coverage | AD-7, AD-10, AD-11 |
| E05 | Independent app rollout, direct skill/retrieval smoke gates, index compatibility, operations and provenance | `.github/workflows/`, Bicep settings, App Insights, linked workspace, per-app release records | AD-1, AD-2, AD-3, AD-7, AD-8, AD-10, AD-11 |

**Reconciled planning contracts:** the initiative and all six epics adopt AD-10/AD-11. Internal-module, colocation and main-proxy routing decisions remain superseded history. E04 verifies direct Search skill calls, persisted index compatibility and no app communication. E03 remains indexed-only, without enrichment routes, client or startup/readiness coupling. All six epics remain unrefined, with no child stories/plans or implementation; E00's suggested stories are not implemented work. Epic dependencies and capability ownership do not change.

## Explicitly deferred decisions

| Decision | Owner | Trigger |
|---|---|---|
| Exact Foundry model and deployment | E03/E05 | Before knowledge-base synthesis implementation; verify supported configuration, region, quota, and price |
| Foundry vision-capable model deployment and diagram prompt/output contract | E02/E05 | Before diagram representation implementation; verify supported image inputs, authentication, structured output, region, quota, and cost |
| Claim-status labels and claim-level citation coverage | Later project phase | Revisit when the product adds explicit/inferred/uncertain labels and per-claim citation behavior |
| Whether DEV Free Search limits fit the real corpus | E01/E02 | After representative corpus inspection |
| PROD Search tier | E05 | Before first PROD promotion; use Free only if its limits and features remain acceptable |
| User authentication and authorization | E03/E05 | Before exposing the assistant beyond the portfolio boundary |
| Corpus and diagram licensing | E00 | Before publishing the intended public repository or GHCR image |
| Exact package, SDK, GitHub Action, Bicep API, and model versions | E00 | During foundation implementation and lockfile creation |
| Private networking and private endpoints | E05 | Only if the portfolio scope changes to sensitive data or regulated deployment |
| Separate frontend hosting | E03 | Only if the main UI/API container boundary becomes a real constraint |
| Concrete E02 data fields, image formats and model token ceiling | E02 with E01 mappings | Before first skill implementation; publish schema/fixtures within the binding HTTP/version/limit rules |
| Per-app probe intervals, startup allowance and HTTP scaling targets | E00/E02 | Before first DEV indexing; measure direct Search→enrichment scale-from-zero and main retrieval separately against bounded defaults |
| Numeric model spend caps and artifact/index-generation retention | E02/E05 | Before enabling billable inference / first PROD promotion respectively; fit the owner's budget and rollback window |
| Additional indexing orchestration or jobs | E01 | Only if Foundry IQ's Blob indexer and skillset cannot meet measured corpus-processing requirements |
| Dedicated database or graph store | E01/E02 | Only if Blob metadata and Search documents cannot satisfy the measured contracts |

## Open questions

- Which Azure subscription and region will be used? Owner: user/E00, before provisioning.
- Which exact Foundry model deployment is available in the chosen region and subscription? Owner: E02/E03/E05, before model integration.
