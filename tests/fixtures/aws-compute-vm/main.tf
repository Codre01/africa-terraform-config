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

module "network" {
  source = "../../../modules/aws/network"

  name               = var.name
  az_count           = 2
  single_nat_gateway = true
  app_port           = 8080

  tags = {
    Environment = "test"
    Project     = "africa-terraform-config"
    Owner       = "terratest"
  }
}

module "compute" {
  source = "../../../modules/aws/compute-vm"

  name                  = var.name
  vpc_id                = module.network.vpc_id
  subnet_ids            = module.network.private_subnet_ids
  alb_subnet_ids        = module.network.public_subnet_ids
  app_security_group_id = module.network.app_security_group_id
  web_security_group_id = module.network.web_security_group_id

  instance_type     = "t3.micro"
  min_size          = 1
  desired_capacity  = 1
  max_size          = 1
  app_port          = 8080
  health_check_path = "/"

  tags = {
    Environment = "test"
    Project     = "africa-terraform-config"
    Owner       = "terratest"
  }
}

output "alb_dns_name" {
  value = module.compute.alb_dns_name
}

output "alb_arn" {
  value = module.compute.alb_arn
}

output "asg_name" {
  value = module.compute.asg_name
}

output "vpc_id" {
  value = module.network.vpc_id
}
