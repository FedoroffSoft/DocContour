FROM python:3.13-slim

COPY --from=ghcr.io/astral-sh/uv:0.10.12 /uv /usr/local/bin/uv

WORKDIR /app

COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project

COPY diagram_enrichment/ ./diagram_enrichment/

EXPOSE 8000
CMD ["/app/.venv/bin/uvicorn", "diagram_enrichment.api:app", "--host", "0.0.0.0", "--port", "8000"]