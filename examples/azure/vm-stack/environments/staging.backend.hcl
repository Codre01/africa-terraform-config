# Remote state backend for the staging environment.
resource_group_name  = "myapp-terraform-state-rg"
storage_account_name = "myapptfstate-staging"
container_name       = "tfstate"
key                  = "vm-stack/staging/terraform.tfstate"
