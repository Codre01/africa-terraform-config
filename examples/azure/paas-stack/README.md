# Azure PaaS Stack Example

An App Service-based application stack on Azure: network module (VNet,
subnets, NSGs, NAT gateway, private DNS zones), the paas module (App Service
plan + Linux web app with regional VNet integration), and the storage module
(Storage account with a blob private endpoint).

The interesting part is the wiring: the web app reaches the storage account
**entirely privately** — outbound app traffic enters the VNet through
regional VNet integration, and the storage account has no public endpoint.

## Usage

```bash
cd examples/azure/paas-stack
terraform init -backend=false
terraform apply -var-file=environments/dev.tfvars
```

The app URL is printed as the `app_url` output.

## Environments

| File | Plan SKU | Storage |
|---|---|---|
| `environments/dev.tfvars` | B1 | LRS (module default) |
| `environments/staging.tfvars` | P0v3 | LRS |
| `environments/prod.tfvars` | P1v3 | LRS |

Remote state works exactly as in `../vm-stack`: bootstrap the storage account
with `../state-bootstrap`, then
`terraform init -backend-config=environments/dev.backend.hcl`.

## Before you apply

- `name` becomes `<name>.azurewebsites.net` and must be **globally unique**
  across all of Azure. Change it in the tfvars files.
- `storage_account_name` must also be globally unique (3-24 lowercase
  alphanumerics). Change it too.

## Granting the app access to storage

The app's system-assigned identity is printed as
`app_identity_principal_id`. Assign it a role on the storage account:

```bash
az role assignment create \
  --assignee <app_identity_principal_id> \
  --role "Storage Blob Data Contributor" \
  --scope /subscriptions/<sub>/resourceGroups/<rg>/providers/Microsoft.Storage/storageAccounts/<account>
```

## Notes

- Regional VNet integration requires a Basic-tier plan or higher; the module
  defaults to B1 for that reason.
- The integration subnet (default `10.0.30.0/24`) is created by the paas
  module with the `Microsoft.Web/serverFarms` delegation; keep it clear of
  the network module's subnets (public=0, private=10, database=20).
