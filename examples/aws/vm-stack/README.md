# AWS VM Stack Example

A complete VM-based application stack on AWS, wiring together the repository
modules: network, compute (EC2 + ASG + ALB), database (RDS PostgreSQL),
storage (S3), and monitoring (CloudWatch alarms, optional CloudTrail and
GuardDuty).

One parameterized stack, three environments. Environment differences live in
`environments/*.tfvars`; state backend settings live in
`environments/*.backend.hcl`.

## Layout

```
vm-stack/
├── backend.tf                  # Partial S3 backend configuration
├── providers.tf                # AWS provider, region from var.region
├── variables.tf                # Stack inputs (validated)
├── main.tf                     # Module wiring
├── outputs.tf                  # app_url, db_endpoint, bucket, alarms
└── environments/
    ├── dev.tfvars              # Minimal, single NAT, no multi-AZ
    ├── staging.tfvars          # Production-like sizing
    ├── prod.tfvars             # Multi-AZ, deletion protection, auditing
    ├── dev.backend.hcl         # Remote state: bucket, key, lock table
    ├── staging.backend.hcl
    └── prod.backend.hcl
```

## Quick start (local state)

```bash
cd examples/aws/vm-stack
terraform init -backend=false
terraform plan -var-file=environments/dev.tfvars
terraform apply -var-file=environments/dev.tfvars
```

The application URL is printed as the `app_url` output.

## Remote state

1. Create the state bucket and lock table once per account:

   ```bash
   cd ../state-bootstrap
   terraform init -backend=false
   terraform apply
   ```

2. Initialize this stack against remote state:

   ```bash
   terraform init -backend-config=environments/dev.backend.hcl
   terraform apply -var-file=environments/dev.tfvars
   ```

Edit the `*.backend.hcl` files to match the bucket names output by
`state-bootstrap`. On Terraform >= 1.10 you can replace `dynamodb_table`
with `use_lockfile = true` for S3-native locking.

## Sensitive values

Never commit secrets. Pass them via environment variables:

```bash
export TF_VAR_alarm_notification_email="ops@example.com"
```

## Cost notes

- `dev` uses a single NAT gateway and `t3.micro`/`db.t3.micro` to stay cheap.
- `prod` runs one NAT gateway per AZ, multi-AZ RDS, and 3+ instances.
- CloudTrail is account-level: enable it in only ONE stack per account
  (`enable_cloudtrail = true` in prod, false elsewhere).

See `docs/multi-region.md` for a multi-region variant of this stack and
`../../../modules/aws/*/README.md` for per-module inputs.
