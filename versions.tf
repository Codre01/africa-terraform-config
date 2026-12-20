# Canonical version baseline for this repository.
#
# This root file documents the pinned versions. It is not a deployable root
# module: each module under modules/ copies the relevant required_providers
# block into its own versions.tf (see CONTRIBUTING.md), and deployable stacks
# under examples/ pin versions the same way.
#
# Last verified against the Terraform Registry: 2026-12-20
#   - Terraform:        1.17.3
#   - hashicorp/aws:     6.75.0
#   - hashicorp/azurerm: 5.16.0
#   - hashicorp/tls:     4.x (used by the AWS kubernetes module for IRSA)

terraform {
  required_version = "~> 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}
