# Go-Public Checklist

Everything to verify before (and after) making this repository public.
Items marked [x] are done as of the v1.0.0 release; the rest are
repository-settings actions only a maintainer can perform.

## Repository contents

- [x] `LICENSE` — MIT, at the repository root
- [x] `README.md` — vision, architecture, quick starts per cloud, module and
      docs index
- [x] `CONTRIBUTING.md` — branching, Conventional Commits, PR process,
      module standards
- [x] `SECURITY.md` — private vulnerability reporting, supported versions,
      security posture
- [x] `CHANGELOG.md` — Keep a Changelog format + semantic versioning policy
- [x] Issue templates — bug report, feature request, blank issue, and a
      `config.yml` routing security reports to private advisories
- [x] Pull request template — testing and security checklist
- [x] `PLAN.md` — development plan with all phases complete

## License headers

**Decision: no per-file license headers.** The root `LICENSE` file covers
the whole repository, which is the norm for Terraform module collections
(the upstream terraform-aws-modules and Azure verifiable-modules projects
follow the same pattern). Per-file headers in `.tf` files would add noise to
every module and drift out of sync. If a maintainer later wants headers,
apply them in a single dedicated commit so history stays readable.

## Repository settings (maintainer actions on GitHub)

- [ ] Enable **private vulnerability reporting** (Settings → Security →
      Advisory reporting) so SECURITY.md's preferred channel works
- [ ] Enable **Dependabot** security updates for `tests/go.mod` and
      GitHub Actions
- [ ] Configure **branch protection** on `main` per
      [docs/ci-cd.md](ci-cd.md#branch-protection-recommended-settings-for-main)
- [ ] Add repository topics: `terraform`, `aws`, `azure`, `africa`,
      `nigeria`, `infrastructure-as-code`
- [ ] Set the repository description and website link
- [ ] Enable **Discussions** (referenced by the issue template config)
- [ ] Add a social preview image (optional)

## CI/CD secrets and variables (maintainer actions)

- [ ] OIDC plan-on-PR: set `AWS_PLAN_ROLE_ARN` / `AZURE_PLAN_*` variables per
      [docs/ci-cd.md](ci-cd.md#planyml--plan-on-pr-with-oidc-no-stored-secrets)
      — read-only roles only
- [ ] Integration tests: set `AWS_TEST_ROLE_ARN` / `AZURE_TEST_*` variables
      with write-capable roles **scoped to a dedicated test
      account/subscription** — see [docs/testing.md](testing.md)
- [ ] Verify no secrets were ever committed: review git history
      (`git log -p | grep -iE "password|secret|AKIA"`) before going public

## Release

- [x] `VERSION` bumped and `CHANGELOG.md` release section written
- [x] Tag `v1.0.0` created (annotated)
- [ ] Push `main` and the tag: `git push origin main v1.0.0` — this triggers
      the Release workflow, which creates the GitHub release
- [ ] Announce (optional): post on the project's channels
