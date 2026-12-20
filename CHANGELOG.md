# Changelog

All notable changes to this project are recorded here. Release entries are
generated from Conventional Commits and prepended automatically by the
Release workflow (`.github/workflows/release.yml`) on tag push.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and
this project adheres to [Semantic Versioning](https://semver.org/) (policy
finalized in Phase 11).

## Unreleased

### Added

- Phase 9: GitHub Actions CI/CD pipelines — fmt/validate/tflint on every
  module and example, tfsec and Checkov security scanning, OIDC-federated
  plan-on-PR for AWS and Azure examples, and a tag-driven release workflow
  (version bump + changelog entry + GitHub release).

### Security

- Hardening pass driven by tfsec: ALB drops invalid header fields, SNS alarm
  topic encrypted with the AWS managed key, state lock table encrypted at
  rest, AKS RBAC enabled explicitly. Intentional deviations (public web tier,
  quickstart HTTP listener, SSE-S3 baseline, EKS public endpoint default) are
  documented with inline tfsec ignores; see docs/ci-cd.md.
