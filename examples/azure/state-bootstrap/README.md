# Azure State Bootstrap

One-time setup of remote state infrastructure for all Azure examples in this
repository: a resource group, a Storage account, and a blob container for
state files.

Run this ONCE per Azure subscription (not per environment — one storage
account and container can serve every stack and environment; separate state
files per stack/environment via the `key` in each `backend.hcl`).

## Usage

```bash
cd examples/azure/state-bootstrap
terraform init -backend=false
terraform apply -var="storage_account_name=myapptfstate"
```

The `backend_hcl_example` output prints a ready-to-copy backend block. Paste
the values into each stack's `environments/*.backend.hcl`, then:

```bash
cd ../vm-stack
terraform init -backend-config=environments/dev.backend.hcl
```

## Design notes

- The account uses an exact name (raw resources, not the `storage` module)
  because backend configuration must match precisely.
- Blob versioning is enabled so state history is recoverable; soft delete
  retains deleted blobs for 30 days.
- TLS 1.2 minimum and HTTPS-only are enforced.
- **State locking is automatic**: the azurerm backend takes a blob lease on
  the state file — no separate lock table or resource is needed (unlike the
  AWS S3 + DynamoDB pattern).
- Access is controlled by RBAC/account keys. For stricter setups, add storage
  firewall rules or a private endpoint and run Terraform from inside the VNet.
- Keep this bootstrap's own state local (or in a separate, protected backend).

## Cleanup

`terraform destroy` removes the resource group with the account and container.
State files inside are deleted with them — make sure no stack still references
this backend first.
