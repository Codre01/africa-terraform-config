# Contributing to Africa Terraform Config

Thank you for considering a contribution. This project is developed in phases
tracked in [PLAN.md](PLAN.md); pick an open ticket or propose a new one via an
issue before starting large work.

## Branching

- `main` is the integration branch and always passes CI.
- Branch from `main` using a descriptive name:
  - `feat/aws-network-module`
  - `fix/azure-nsg-rule`
  - `docs/region-guide`

## Commits

- Follow [Conventional Commits](https://www.conventionalcommits.org/):
  `feat|fix|docs|chore|test|ci(<scope>): <summary>`.
- Keep history clean: one logical commit per phase of work, no
  attribution or co-author trailers.
- Example: `feat(aws): add network module with multi-AZ subnets`.

## Pull requests

1. Keep PRs focused on a single ticket or phase.
2. Run `terraform fmt -recursive` and `terraform validate` in every module
   you touched before opening the PR.
3. Describe what changed, which ticket it closes, and how you tested it.
4. CI (fmt, validate, tflint, tfsec, Checkov) must pass before merge.

## Module standards

Every module under `modules/` must include:

- `versions.tf` — copy the relevant provider pin from the root `versions.tf`.
- `variables.tf` — every variable has a `type`, a `description`, and
  validation where a wrong value would deploy something broken.
- `outputs.tf` — documented outputs needed to wire modules together.
- `README.md` — usage example, input/output tables, and design notes.
- Sensible, secure defaults (encryption on, public access off, least privilege).
- Regions are always inputs, never hardcoded.
- `tags` variables validate the required keys `Environment`, `Project`, and
  `Owner`, and modules auto-apply the `Region` tag — see
  [docs/tagging-strategy.md](docs/tagging-strategy.md). New modules must
  follow the same pattern.

## Reporting issues

Open an issue with the module path, Terraform version, provider version, and
a minimal reproduction where possible.
