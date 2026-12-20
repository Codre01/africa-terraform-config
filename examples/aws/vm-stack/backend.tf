terraform {
  # Partial configuration: values come from environments/<env>.backend.hcl.
  # Quick start with local state:  terraform init -backend=false
  # Remote state:                  terraform init -backend-config=environments/dev.backend.hcl
  #
  # See ../state-bootstrap to create the state bucket and lock table first.
  # On Terraform >= 1.10 you can replace dynamodb_table in the backend.hcl
  # with use_lockfile = true (S3 native locking, no DynamoDB needed).
  backend "s3" {}
}
