# AWS regions are provider-level: each region gets its own aliased provider,
# and modules receive the right one via the providers map. Route 53 is a
# global service, so it uses the default (unaliased) provider.
provider "aws" {
  region = var.primary_region
  alias  = "primary"
}

provider "aws" {
  region = var.failover_region
  alias  = "failover"
}

provider "aws" {
  region = var.primary_region
}
