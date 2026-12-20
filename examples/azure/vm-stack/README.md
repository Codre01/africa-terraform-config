# Azure VM Stack Example

A complete VM-based application stack on Azure, wiring together the repository
modules: network (VNet, subnets, NSGs, NAT gateway), compute (VM scale set +
Standard load balancer), database (PostgreSQL flexible server, private access
only), and monitoring (Log Analytics, activity log, optional Defender).

One parameterized stack, three environments. Environment differences live in
`environments/*.tfvars`; state backend settings live in
`environments/*.backend.hcl`.

## Layout

```
vm-stack/
├── backend.tf                  # Partial azurerm backend configuration
├── providers.tf                # azurerm provider (features {})
├── variables.tf                # Stack inputs (validated, secrets sensitive)
├── main.tf                     # Module wiring + delegated DB subnet
├── outputs.tf                  # app_url, db_fqdn, workspace, identity
└── environments/
    ├── dev.tfvars              # Minimal, burstable DB
    ├── staging.tfvars          # Zonal VMs, SameZone HA
    ├── prod.tfvars             # 3-zone VMs, ZoneRedundant DB, Defender
    ├── dev.backend.hcl         # Remote state: storage account, container, key
    ├── staging.backend.hcl
    └── prod.backend.hcl
```

## Quick start (local state)

```bash
cd examples/azure/vm-stack
export TF_VAR_admin_ssh_key="ssh-ed25519 AAAA..."          # required
export TF_VAR_db_administrator_password="correct-horse..." # required

terraform init -backend=false
terraform plan -var-file=environments/dev.tfvars
terraform apply -var-file=environments/dev.tfvars
```

The application URL is printed as the `app_url` output.

## Remote state

1. Create the state storage account and container once per subscription:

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

Edit the `*.backend.hcl` files to match the names output by
`state-bootstrap`. The azurerm backend locks state with blob leases
automatically — no separate lock resource is needed.

## Sensitive values

Never commit secrets. `admin_ssh_key` and `db_administrator_password` are
sensitive required variables with no defaults; supply them via `TF_VAR_*`
environment variables or a gitignored secrets tfvars file.

## Architecture notes

- The database uses **private access only**: this stack creates a subnet
  delegated to `Microsoft.DBforPostgreSQL/flexibleServers` (default
  `10.0.40.0/24`, adjustable via `db_delegated_subnet_prefix`) and links the
  `privatelink.postgres.database.azure.com` private DNS zone from the network
  module. The server has no public endpoint.
- VMs run in the private subnet behind a Standard load balancer; outbound
  internet comes from the network module's NAT gateway.
- Defender for Cloud is subscription-level: enable it in only ONE stack per
  subscription (`enable_defender = true` in prod, false elsewhere).

See `docs/multi-region.md` for a multi-region variant and
`../../../modules/azure/*/README.md` for per-module inputs.
