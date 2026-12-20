# Tagging Strategy

Every resource created by this project's modules carries a consistent set of
tags, enforced in code — not just documented.

## The standard

| Tag | Required from caller | Applied by | Purpose |
|---|---|---|---|
| `Environment` | Yes | validation in every module's `tags` variable | `dev`, `staging`, `prod` — drives cost allocation and alarm routing |
| `Project` | Yes | validation in every module's `tags` variable | Application or repository name |
| `Owner` | Yes | validation in every module's `tags` variable | Team alias or email responsible for the resource |
| `Region` | No | auto-applied by every module | Cloud region of the resource (AWS: current region data source; Azure: the module's `location` input) |

If a module call omits any of the three required keys, `terraform plan`
fails with a clear validation error before anything is created.

## Example

```hcl
module "network" {
  source = ".../modules/aws/network"
  name   = "myapp-prod"

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team-payments@example.com"
  }
  # Region = "af-south-1" is added automatically — do not set it yourself.
}
```

## Guidance

- **Environment**: keep to `dev`, `staging`, `prod` so cost reports and
  dashboards group cleanly. Use separate module calls (or workspaces) per
  environment rather than inventing new tag values.
- **Owner**: prefer a team alias over an individual so tags survive staff
  changes.
- **Region**: never set manually — modules apply it automatically so it can
  never drift from the actual deployment region.
- **AWS accounts**: additionally set provider-level `default_tags` for
  organization-wide tags (cost center, compliance class) that modules should
  not know about.
- **Cost allocation**: activate the four tags as cost allocation tags in the
  AWS Billing console / Azure Cost Management so spend per environment,
  project, and region is reportable from day one.
