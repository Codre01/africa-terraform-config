# Remote state backend for the dev environment.
# Create the storage account and container first: see ../../state-bootstrap.
resource_group_name  = "myapp-terraform-state-rg"
storage_account_name = "myapptfstate-dev"
container_name       = "tfstate"
key                  = "vm-stack/dev/terraform.tfstate"
