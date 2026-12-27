# Contributing

- Open a focused pull request against `main`. Describe the change and how you
  verified it.
- Follow the [quickstart](README.md#run-and-test-locally) for enrichment changes.
  Keep `pyproject.toml` and `uv.lock` in sync when changing dependencies.
- Check the [PR validation workflow](.github/workflows/pr-validation.yml) for
  the test, dependency audit, image build, and Bicep commands. Resolve failures
  before requesting a merge.
- Keep credentials, deployment-specific secret values, and restricted source
  documents or diagrams out of Git and container images. Use synthetic or
  approved fixtures.
- Report potential vulnerabilities privately through the [security policy](SECURITY.md).
