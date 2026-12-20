bucket         = "myapp-terraform-state-staging"
key            = "kubernetes-stack/staging/terraform.tfstate"
region         = "af-south-1"
dynamodb_table = "myapp-terraform-locks"
encrypt        = true
