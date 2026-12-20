## Summary

<!-- What does this PR change, and which PLAN.md ticket (if any) does it
     close? -->

## Changes

-

## Testing

<!-- How did you verify this? Run before opening the PR:
     - terraform fmt -recursive && terraform validate in every touched module
     - CI must pass: fmt, validate, tflint, tfsec, Checkov, test compile
     - For module behavior changes: run the relevant Terratest suite
       (see docs/testing.md) or explain why it was not run -->

-

## Checklist

- [ ] `terraform fmt -recursive` and `terraform validate` pass in touched directories
- [ ] Module READMEs updated if inputs/outputs changed
- [ ] CHANGELOG.md `## Unreleased` updated (if user-facing)
- [ ] New variables have type, description, and validation where needed
- [ ] Required tags (`Environment`, `Project`, `Owner`) still enforced
- [ ] No secrets, account IDs, or credentials in the diff
