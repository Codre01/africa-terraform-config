# Remote state backend for the production environment.
bucket         = "myapp-terraform-state-prod"
key            = "vm-stack/prod/terraform.tfstate"
region         = "af-south-1"
dynamodb_table = "myapp-terraform-locks"
encrypt        = true
