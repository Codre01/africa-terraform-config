bucket         = "myapp-terraform-state-prod"
key            = "kubernetes-stack/prod/terraform.tfstate"
region         = "af-south-1"
dynamodb_table = "myapp-terraform-locks"
encrypt        = true
