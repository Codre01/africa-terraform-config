terraform {
  # Partial configuration: values come from environments/<env>.backend.hcl.
  # Quick start with local state:  terraform init -backend=false
  # Remote state:                  terraform init -backend-config=environments/dev.backend.hcl
  backend "azurerm" {}
}
