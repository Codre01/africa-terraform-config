# AWS State Bootstrap

One-time setup of remote state infrastructure for all AWS examples in this
repository: an S3 bucket for state files and a DynamoDB table for locking.

Run this ONCE per AWS account (not per environment — one bucket and one lock
table can serve every stack and environment; separate state files per
stack/environment via the `key` in each `backend.hcl`).

## Usage

```bash
cd examples/aws/state-bootstrap
terraform init -backend=false
terraform apply \
  -var="state_bucket_name=myapp-terraform-state" \
  -var="lock_table_name=myapp-terraform-locks"
```

The `backend_hcl_example` output prints a ready-to-copy backend block. Paste
the values into each stack's `environments/*.backend.hcl`, then:

```bash
cd ../vm-stack
terraform init -backend-config=environments/dev.backend.hcl
```

## Design notes

- The bucket uses exact names (raw resources, not the `storage` module, which
  appends the account ID) because backend configuration must match precisely.
- Versioning is enabled so state history is recoverable; old versions expire
  after 90 days.
- Encryption (SSE-S3) and full public access block are enabled.
- The lock table uses on-demand billing — effectively free at typical usage.
- On Terraform >= 1.10, prefer `use_lockfile = true` in backend.hcl (S3
  native locking) and skip the DynamoDB table entirely.
- Keep this bootstrap's own state local (or in a separate, protected backend).
  Losing it means re-creating references, not losing application state.

## Cleanup

`terraform destroy` removes the bucket and table. The bucket must be empty
(or use `force_destroy`) — state files inside it are deleted with it.
