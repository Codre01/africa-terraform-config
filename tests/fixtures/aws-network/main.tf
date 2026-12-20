terraform {
  required_version = "~> 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "name" {
  type = string
}

variable "region" {
  type    = string
  default = "af-south-1"
}

variable "single_nat_gateway" {
  type    = bool
  default = true
}

variable "az_count" {
  type    = number
  default = 2
}

module "network" {
  source = "../../../modules/aws/network"

  name               = var.name
  az_count           = var.az_count
  single_nat_gateway = var.single_nat_gateway

  tags = {
    Environment = "test"
    Project     = "africa-terraform-config"
    Owner       = "terratest"
  }
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "public_subnet_ids" {
  value = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.network.private_subnet_ids
}

output "database_subnet_ids" {
  value = module.network.database_subnet_ids
}

output "nat_gateway_ids" {
  value = module.network.nat_gateway_ids
}

output "web_security_group_id" {
  value = module.network.web_security_group_id
}

output "app_security_group_id" {
  value = module.network.app_security_group_id
}

output "database_security_group_id" {
  value = module.network.database_security_group_id
}
