terraform {
  required_version = "~> 1.17.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }
}

provider "azurerm" {
  features {}
}

variable "name" {
  type = string
}

variable "location" {
  type    = string
  default = "southafricanorth"
}

variable "enable_nat_gateway" {
  type    = bool
  default = true
}

module "network" {
  source = "../../../modules/azure/network"

  name               = var.name
  location           = var.location
  enable_nat_gateway = var.enable_nat_gateway

  tags = {
    Environment = "test"
    Project     = "africa-terraform-config"
    Owner       = "terratest"
  }
}

output "resource_group_name" {
  value = module.network.resource_group_name
}

output "vnet_id" {
  value = module.network.vnet_id
}

output "vnet_name" {
  value = module.network.vnet_name
}

output "public_subnet_id" {
  value = module.network.public_subnet_id
}

output "private_subnet_id" {
  value = module.network.private_subnet_id
}

output "database_subnet_id" {
  value = module.network.database_subnet_id
}

output "app_nsg_id" {
  value = module.network.app_nsg_id
}

output "nat_gateway_id" {
  # coalesce keeps the output a plain string when the NAT gateway is
  # disabled (the module output is null in that case).
  value = coalesce(module.network.nat_gateway_id, "")
}
