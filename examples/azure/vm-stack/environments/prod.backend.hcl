# Remote state backend for the production environment.
resource_group_name  = "myapp-terraform-state-rg"
storage_account_name = "myapptfstate-prod"
container_name       = "tfstate"
key                  = "vm-stack/prod/terraform.tfstate"
