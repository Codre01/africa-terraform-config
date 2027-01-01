# AWS Compute VM Module

Production-style virtual machine hosting on AWS: an internet-facing
application load balancer in front of an Auto Scaling Group of EC2 instances
running in private subnets. Designed to wire directly into the outputs of the
[network module](../network).

## Features

- Application load balancer across at least two AZs (public subnets)
- Auto Scaling Group in private subnets with ELB health checks
- Launch template with IMDSv2 enforced, encrypted gp3 root volumes, and
  latest Amazon Linux 2023 AMI looked up automatically (or bring your own
  `ami_id`)
- IAM instance profile with the SSM core policy attached, so instances are
  manageable via Session Manager with no public IPs and no open SSH
- User-data templating: a default template starts a minimal HTTP server that
  passes the ALB health check out of the box; bring your own template file
  and variables for real applications
- Optional HTTPS: pass `certificate_arn` and the ALB serves 443 and redirects
  HTTP to HTTPS

## Usage

```hcl
provider "aws" {
  region = "af-south-1" # Cape Town — nearest AWS region to Nigeria
}

module "network" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/aws/network"

  name = "myapp-prod"
}

module "compute" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/aws/compute-vm"

  name                  = "myapp-prod"
  vpc_id                = module.network.vpc_id
  subnet_ids            = module.network.private_subnet_ids
  alb_subnet_ids        = module.network.public_subnet_ids
  app_security_group_id = module.network.app_security_group_id
  web_security_group_id = module.network.web_security_group_id

  app_port          = 8080 # must match the network module's app_port
  health_check_path = "/health"
  instance_type     = "t3.small"
  min_size          = 2
  max_size          = 6

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}

output "url" {
  value = "http://${module.compute.alb_dns_name}"
}
```

For local development against this repository, use relative paths
(`source = "../../../../modules/aws/compute-vm"`).

## Custom user data

Pass `user_data_template_file` (a path rendered with `templatefile()`) and
`user_data_vars`. The template always receives `name`, `app_port`, and
`health_check_path`:

```hcl
module "compute" {
  # ...
  user_data_template_file = "${path.module}/templates/install.sh.tftpl"
  user_data_vars = {
    app_version = "1.4.2"
  }
}
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Name prefix for all resources (1-32 chars) |
| `vpc_id` | `string` | required | VPC ID (network module `vpc_id`) |
| `subnet_ids` | `list(string)` | required | Instance subnets (network module `private_subnet_ids`) |
| `alb_subnet_ids` | `list(string)` | required | ALB subnets, min 2 AZs (network module `public_subnet_ids`) |
| `app_security_group_id` | `string` | required | Instance security group (network module `app_security_group_id`) |
| `web_security_group_id` | `string` | required | ALB security group (network module `web_security_group_id`) |
| `ami_id` | `string` | `null` | Custom AMI; defaults to latest Amazon Linux 2023 x86_64 |
| `instance_type` | `string` | `"t3.micro"` | EC2 instance type |
| `key_name` | `string` | `null` | SSH key pair; null disables direct SSH (SSM still works) |
| `min_size` / `desired_capacity` / `max_size` | `number` | `2` / `2` / `4` | ASG sizing |
| `app_port` | `number` | `8080` | Application port; must match the network module |
| `health_check_path` | `string` | `"/health"` | ALB health check path |
| `certificate_arn` | `string` | `null` | ACM certificate for HTTPS with HTTP->HTTPS redirect |
| `user_data_template_file` | `string` | `null` | Custom user-data template path |
| `user_data_vars` | `map(string)` | `{}` | Extra template variables |
| `additional_policy_arns` | `list(string)` | `[]` | Extra IAM policies for the instance role |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `alb_dns_name` | ALB DNS name — point users or a Route 53 alias here |
| `alb_arn` / `alb_zone_id` | ALB ARN and Route 53 zone ID |
| `alb_arn_suffix` | ALB ARN suffix for CloudWatch alarm dimensions (monitoring module input) |
| `target_group_arn` | Target group ARN |
| `asg_name` | Auto Scaling Group name |
| `launch_template_id` | Launch template ID |
| `ami_id` | AMI actually used |
| `instance_role_name` / `instance_role_arn` | Instance IAM role |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| aws provider | `~> 6.75` |
