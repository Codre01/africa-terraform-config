# Changelog

All notable changes to this project are recorded here. Release entries are
generated from Conventional Commits and prepended automatically by the
Release workflow (`.github/workflows/release.yml`) on tag push.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and
this project adheres to [Semantic Versioning](https://semver.org/).

## Versioning

This project follows [Semantic Versioning](https://semver.org/) (MAJOR.MINOR.PATCH):

- **MAJOR** — breaking changes to module inputs, outputs, or resource
  addresses (e.g. renaming a variable, removing an output, replacing a
  resource). Migration notes are required in the release entry.
- **MINOR** — new modules, new optional variables, new outputs, new example
  stacks. Backward compatible.
- **PATCH** — bug fixes, documentation, CI changes, dependency version bumps
  within the pinned ranges.

Pre-1.0 releases (`0.x.y`) may include breaking changes in MINOR bumps.
Releases are cut by pushing a `vX.Y.Z` tag; the Release workflow bumps
`VERSION`, prepends the changelog entry, and creates the GitHub release.
Provider and Terraform version pins live in `versions.tf` /
`.terraform-version` and follow their own compatibility ranges (`~>`).

## Unreleased

## 1.0.0 (2026-12-20)

First stable release: all planned phases complete.

### Added

- 14 modules across AWS and Azure: network, compute (VM / Kubernetes /
  PaaS), database, storage, and monitoring for each cloud, with validated
  inputs, secure defaults, and per-module READMEs.
- 9 example stacks: dev/staging/prod environments per cloud (VM, Kubernetes,
  PaaS), multi-region failover examples (Route 53 / Traffic Manager), and
  remote state bootstrap for both clouds.
- Phase 8: example environment stacks with per-environment tfvars and
  backend configs; secrets handled via TF_VAR environment variables.
- Phase 9: GitHub Actions CI/CD pipelines — fmt/validate/tflint on every
  module and example, tfsec and Checkov security scanning, OIDC-federated
  plan-on-PR for AWS and Azure examples, and a tag-driven release workflow
  (version bump + changelog entry + GitHub release).
- Phase 10: Terratest suites for the AWS and Azure network and compute-vm
  modules (tests/aws, tests/azure with fixtures under tests/fixtures),
  asserting on both Terraform outputs and the cloud APIs. CI runs
  build/vet/test on every PR (deployment tests skip without credentials);
  full deployment tests run on manual workflow dispatch with OIDC.
  scripts/test-coverage.sh reports module test/example/docs coverage.
- Phase 11: full README with architecture diagrams and quick starts, region
  selection guide (docs/regions.md), cost notes (docs/cost.md), SECURITY.md,
  issue and pull request templates, go-public checklist, and this
  versioning policy.
- Documentation: multi-region latency & failover guide, encryption baseline,
  IAM/RBAC baseline, tagging strategy, CI/CD reference, testing guide.

### Security

- Encryption at rest and in transit enforced across all modules; public
  access blocked by default; least-privilege IAM/RBAC baselines documented.
- Hardening pass driven by tfsec: ALB drops invalid header fields, SNS alarm
  topic encrypted with the AWS managed key, state lock table encrypted at
  rest, AKS RBAC enabled explicitly, Azure storage account uses the
  non-deprecated public_network_access argument. Intentional deviations
  (public web tier, quickstart HTTP listener, SSE-S3 baseline, EKS public
  endpoint default) are documented with inline tfsec ignores; see
  docs/ci-cd.md.
- Required tags (Environment, Project, Owner) validated in every module;
  Region tag applied automatically.
