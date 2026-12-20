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

variable "admin_ssh_key" {
  type      = string
  sensitive = true
}

module "network" {
  source = "../../../modules/azure/network"

  name     = var.name
  location = var.location
  app_port = 8080

  tags = {
    Environment = "test"
    Project     = "africa-terraform-config"
    Owner       = "terratest"
  }
}

module "compute" {
  source = "../../../modules/azure/compute-vm"

  name                = var.name
  resource_group_name = module.network.resource_group_name
  location            = module.network.location

  subnet_id  = module.network.private_subnet_id
  app_nsg_id = module.network.app_nsg_id
  app_asg_id = module.network.app_asg_id

  vm_sku         = "Standard_B2s"
  instance_count = 1
  admin_username = "terratest"
  admin_ssh_key  = var.admin_ssh_key
  app_port       = 8080

  tags = {
    Environment = "test"
    Project     = "africa-terraform-config"
    Owner       = "terratest"
  }
}

output "lb_public_ip_address" {
  value = module.compute.lb_public_ip_address
}

output "vmss_name" {
  value = module.compute.vmss_name
}

output "resource_group_name" {
  value = module.network.resource_group_name
}
