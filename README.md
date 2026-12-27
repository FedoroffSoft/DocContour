# DocContour

DocContour's diagram-enrichment API is a standalone FastAPI service. You can run
its health endpoint, tests, and container image without an Azure account or
credentials. The first run needs network access to download dependencies and
container base images.

## Run and test locally

Install [uv](https://docs.astral.sh/uv/getting-started/installation/) (CI uses
0.10.12). The commands select Python 3.13; uv can download it if needed. From the
repository root:

```sh
cd services/diagram-enrichment
uv run --python 3.13 --locked --extra dev pytest -q
uv run --python 3.13 --locked uvicorn diagram_enrichment.api:app --host 127.0.0.1 --port 8000
```

In another terminal, run the health check (`curl.exe` in Windows PowerShell):

```sh
curl -fsS http://127.0.0.1:8000/health
```

Expect HTTP 200 and `{"status":"ok"}`. Press `Ctrl+C` in the server terminal
before running the container on the same port.

## Build and run the image

With Docker running, execute these commands from `services/diagram-enrichment`:

```sh
docker build --tag diagram-enrichment:local .
docker run --rm --publish 127.0.0.1:8000:8000 diagram-enrichment:local
```

Repeat the health check above, then press `Ctrl+C` in the Docker terminal to stop
and remove the container.

## Azure prerequisites

For offline infrastructure validation, use the standalone Bicep CLI (CI uses
0.49.2) and the lint/build commands in the [PR workflow](.github/workflows/pr-validation.yml).
The checked-in DEV and PROD parameter files point to placeholder images.

For a real deployment, use an approved Azure subscription and target resource
group, a region with Azure Container Apps capacity, and a registered
`Microsoft.App` resource provider. Confirm the deployment identity can deploy
to the resource group, and supply a real image the Container App can pull.
For GitHub Actions, configure Azure OIDC with a separate user-assigned managed
identity for DEV and PROD. Scope each federated credential to this repository
and its matching GitHub environment. Store deployment identifiers in GitHub
variables; no client secret is needed.
Confirm the environment's cost and identity setup before provisioning. See the
[Azure prerequisites investigation](_bmad-output/initiative-multimodal-project-knowledge-assistant/tickets/epic-project-foundation-environment-bootstrap/tickets/spike-verify-azure-provisioning-and-search-identity-prerequisites.md)
for the remaining deployment preflight.

See [Contributing](CONTRIBUTING.md) and [Security](SECURITY.md). DocContour's
original code is [MIT-licensed](LICENSE); third-party content retains its own terms.
