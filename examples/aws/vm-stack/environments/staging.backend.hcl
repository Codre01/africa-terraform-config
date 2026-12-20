# Remote state backend for the staging environment.
bucket         = "myapp-terraform-state-staging"
key            = "vm-stack/staging/terraform.tfstate"
region         = "af-south-1"
dynamodb_table = "myapp-terraform-locks"
encrypt        = true
