terraform {
  # Partial configuration: values come from environments/<env>.backend.hcl.
  # Quick start with local state:  terraform init -backend=false
  # Remote state:                  terraform init -backend-config=environments/dev.backend.hcl
  #
  # See ../state-bootstrap to create the state storage account and container
  # first. The azurerm backend locks state with blob leases automatically —
  # no separate lock resource is needed.
  backend "azurerm" {}
}
