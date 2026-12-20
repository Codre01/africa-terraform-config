bucket         = "myapp-terraform-state-dev"
key            = "kubernetes-stack/dev/terraform.tfstate"
region         = "af-south-1"
dynamodb_table = "myapp-terraform-locks"
encrypt        = true
