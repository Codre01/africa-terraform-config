# CI/CD Pipelines

All pipelines live in `.github/workflows/` and run on GitHub-hosted runners.
No cloud credentials are stored in GitHub — cloud authentication uses OIDC
federation (details below).

| Workflow | Trigger | What it does |
|---|---|---|
| `ci.yml` | PR, push to `main` | `terraform fmt -check -recursive` on the whole repo; per directory: `init -backend=false`, `validate`, `tflint` (14 modules + 9 example stacks) |
| `security.yml` | PR, push to `main`, weekly | tfsec (blocks on HIGH+), Checkov (soft-fail report) over `modules/` and `examples/` |
| `plan.yml` | PR touching `modules/**` or `examples/**` | `terraform plan` of the dev environment per example stack, authenticated via OIDC, posted as a PR comment |
| `release.yml` | push of tag `vX.Y.Z` | Validates the tag, generates a changelog entry from Conventional Commits, bumps `VERSION`, prepends `CHANGELOG.md`, pushes to `main`, creates the GitHub release |

## ci.yml — fmt, validate, tflint

No setup required. The Terraform version is read from `.terraform-version`.
The directory matrix is explicit: when you add a module or example stack, add
its path to the matrix in `ci.yml` (and to `plan.yml` if it should be planned
on PRs).

tflint uses the root `.tflint.hcl` (passed via `--config`), so per-directory
config files are unnecessary. Module inspection is disabled because
`terraform validate` already covers module wiring.

## security.yml — tfsec and Checkov

Both scanners run in Docker (`aquasec/tfsec`, `bridgecrew/checkov`), which
keeps them independent of third-party GitHub Actions.

- **tfsec blocks the build on HIGH and CRITICAL** findings
  (`--minimum-severity HIGH`). Lower severities are visible in the log.
- **Checkov is soft-fail** while the baseline is adopted: results are posted
  to the job summary and uploaded as an artifact. To make it blocking, remove
  `--soft-fail` from `security.yml`. Resolve findings by fixing the code or
  adding an inline skip with a reason, e.g.:
  `# checkov:skip=CKV_AWS_123: accepted risk — documented in docs/...`

### tfsec ignore convention

Intentional deviations (public web tier, quickstart HTTP listener, SSE-S3
baseline, ...) are suppressed with inline ignores **in the code**, so the
accepted risk is documented exactly where it lives. The syntax has one strict
rule: the `#tfsec:ignore:RULE` comment must be on the line **immediately
above** the flagged line — put any justification on the lines above that:

```hcl
# Justification: why this deviation is accepted and how to harden it.
# tfsec:ignore:aws-elb-http-not-used -- quickstart default, see above.
protocol = "HTTP"
```

When adding a new ignore, re-run the scan locally to confirm it suppresses
the finding:

```bash
docker run --rm -v "$PWD:/src" -w /src aquasec/tfsec:v1.28 \
  --minimum-severity HIGH ./modules   # and ./examples
```

Pin the Docker image tags (e.g. `aquasec/tfsec:v1.28.1`) if you need
reproducible scans.

## plan.yml — plan on PR with OIDC (no stored secrets)

The plan jobs are **inert until you set the repository variables** below
(Settings → Secrets and variables → Actions → Variables). Until then the jobs
skip cleanly, so the workflow is safe to merge before cloud setup.

Plans run with `terraform init -backend=false` (local state): a PR plan shows
the full create-from-scratch plan and never reads or locks remote state. The
dev tfvars of each stack are used. To plan against real remote state instead,
change the init step to
`terraform init -backend-config=environments/dev.backend.hcl` and make sure
the CI role can read (and lock) the state backend.

### AWS setup (one time per account)

1. Create an IAM OIDC provider for `token.actions.githubusercontent.com`
   (thumbprint is handled automatically in the console workflow).
2. Create an IAM role, e.g. `github-actions-plan`, with a trust policy
   allowing the OIDC provider to assume it, conditioned on your repository:

   ```json
   {
     "Effect": "Allow",
     "Principal": { "Federated": "arn:aws:iam::<account-id>:oidc-provider/token.actions.githubusercontent.com" },
     "Action": "sts:AssumeRoleWithWebIdentity",
     "Condition": {
       "StringEquals": { "token.actions.githubusercontent.com:aud": "sts.amazonaws.com" },
       "StringLike": { "token.actions.githubusercontent.com:sub": "repo:<org>/<repo>:*" }
     }
   }
   ```

3. Attach read-only permissions for planning (e.g. `ReadOnlyAccess`, plus
   state backend read if you switch to remote-state plans). **Never attach
   write permissions to a PR-triggered role** — a malicious PR must not be
   able to modify infrastructure.
4. Set repository variables:
   - `AWS_PLAN_ROLE_ARN` = `arn:aws:iam::<account-id>:role/github-actions-plan`
   - `AWS_PLAN_REGION` = `af-south-1` (optional; defaults to this)

### Azure setup (one time per subscription)

1. Register an app registration (Entra ID) and create a **federated
   credential** on it:
   - Issuer: `https://token.actions.githubusercontent.com`
   - Subject identifier: `repo:<org>/<repo>:pull_request` (or
     `repo:<org>/<repo>:ref:refs/heads/main` for branch runs)
   - Audience: `api://AzureADTokenExchange`
2. Assign the app's service principal a **Reader** role on the subscription
   (plus state container read if using remote-state plans). As with AWS, do
   not grant write permissions to a PR-triggered identity.
3. Set repository variables:
   - `AZURE_PLAN_CLIENT_ID` = application (client) ID
   - `AZURE_PLAN_TENANT_ID` = directory (tenant) ID
   - `AZURE_PLAN_SUBSCRIPTION_ID` = subscription ID
   - `AZURE_PLAN_SSH_KEY` (optional) = a real public SSH key for the
     azure/vm-stack plan; otherwise an ephemeral dummy is used (plan never
     applies, so no real secret is involved)

## release.yml — tag-driven releases

Push a semver tag and the workflow does the rest:

```bash
# Bump VERSION and CHANGELOG.md first if you want them in the tagged commit,
# or let the workflow commit them to main after tagging.
git tag v0.9.0
git push origin v0.9.0
```

The workflow:

1. Validates the tag matches `vX.Y.Z`.
2. Generates a changelog entry from the Conventional Commits since the
   previous tag, grouped by type (`feat`, `fix`, `docs`, ...).
3. Writes the version to `VERSION` and prepends the entry to `CHANGELOG.md`
   (above the `## Unreleased` marker), commits both to `main`.
4. Creates the GitHub release with the entry as release notes.

Notes:

- The commit-to-main step needs `contents: write` and will be rejected by
  branch protection on `main`. Either allow the GitHub Actions bot to bypass
  (not recommended) or treat the workflow's commit as informational and apply
  the VERSION/CHANGELOG update via a normal PR.
- The tag must point at a commit that is an ancestor of `main` for the
  post-release commit to fast-forward cleanly.
- `CHANGELOG.md` and the semantic versioning policy are fleshed out in
  Phase 11; the workflow only relies on the `## Unreleased` marker.

## Branch protection (recommended settings for `main`)

Configure under Settings → Branches → `main`:

| Setting | Recommended value |
|---|---|
| Require a pull request before merging | on, 1 approval |
| Dismiss stale pull request approvals when new commits are pushed | on |
| Require status checks to pass before merging | on — require these checks: `fmt -check (whole repo)`, every `validate / tflint` matrix leg, `tfsec — modules and examples`, `compile and vet terratest suites` |
| Require branches to be up to date before merging | on |
| Require linear history | on (matches the one-commit-per-phase policy) |
| Do not allow bypassing the above | on for everyone except a break-glass admin |

Notes:

- The `validate / tflint` matrix legs appear as individual checks; require
  them all, or use a ruleset with a wildcard on the check name.
- `plan.yml` and the integration legs of `test.yml` are **not** required
  checks: they are inert until OIDC variables are configured, and the
  integration tests only run on manual dispatch (see `docs/testing.md`).
- The release workflow commits `VERSION`/`CHANGELOG.md` to `main` directly;
  if branch protection blocks the GitHub Actions bot, apply that update via
  a PR instead (see the release workflow notes above).
