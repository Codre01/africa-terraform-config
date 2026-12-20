# Security Policy

## Supported versions

Security fixes are applied to the latest release on `main`. Once `v1.0.0` is
tagged, the most recent MINOR release line receives security patches; older
lines are best-effort.

| Version | Supported |
|---|---|
| latest release | yes |
| older releases | best-effort |
| `main` branch (unreleased) | yes |

## Reporting a vulnerability

**Please do not report security vulnerabilities through public GitHub
issues.**

Report them privately using one of:

1. **GitHub private vulnerability reporting** — use the "Report a
   vulnerability" button on the repository's Security tab (preferred).
2. **Email** — contact the maintainer listed in the repository profile.

Include where possible:

- The module or example path affected
- Terraform and provider versions
- A description of the issue and its potential impact
- Steps to reproduce or a proof of concept

You should receive an acknowledgement within 7 days. We will work with you
to understand and resolve the issue before any public disclosure.

## Security posture of this project

- CI runs **tfsec** (blocking on HIGH and above) and **Checkov** on every
  pull request — see `.github/workflows/security.yml`.
- Modules default to encryption at rest and in transit, blocked public
  access, and least-privilege IAM — see
  [docs/encryption-baseline.md](docs/encryption-baseline.md) and
  [docs/iam-rbac-baseline.md](docs/iam-rbac-baseline.md).
- Intentional deviations from scanner rules are documented with inline
  `tfsec:ignore` comments explaining the accepted risk — see
  [docs/ci-cd.md](docs/ci-cd.md#tfsec-ignore-convention).
- Cloud authentication in CI uses OIDC federation; no long-lived cloud
  secrets are stored in the repository.

## Scope

This repository contains infrastructure *templates*. Vulnerabilities in the
cloud services themselves (AWS, Azure) should be reported to the respective
vendor. Misconfiguration caused by overriding secure defaults in your own
deployments is outside this policy's scope, though reports are welcome.
