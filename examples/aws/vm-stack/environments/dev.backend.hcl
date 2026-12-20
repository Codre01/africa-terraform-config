# Remote state backend for the dev environment.
# Create the bucket and lock table first: see ../../state-bootstrap.
bucket         = "myapp-terraform-state-dev"
key            = "vm-stack/dev/terraform.tfstate"
region         = "af-south-1"
dynamodb_table = "myapp-terraform-locks"
encrypt        = true
