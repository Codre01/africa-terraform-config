# AWS PaaS Module (Elastic Beanstalk)

Platform-as-a-service application hosting on AWS: an Elastic Beanstalk web
server environment wired into an existing VPC, with instances in private
subnets and (for load-balanced environments) an ALB in public subnets.
Designed to wire directly into the outputs of the
[network module](../network).

## Features

- Elastic Beanstalk application + web server environment in your VPC
- Instances in private subnets with no public IPs
- LoadBalanced (default, multi-AZ) or SingleInstance (cheaper) capacity
- Dedicated IAM service role and instance profile, least-privilege managed
  policies, SSM core attached for Session Manager access
- Enhanced health reporting
- Application port exported as the `PORT` environment variable

## Usage

```hcl
provider "aws" {
  region = "af-south-1" # Cape Town — nearest AWS region to Nigeria
}

module "network" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/aws/network"

  name = "myapp-prod"
}

module "paas" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/aws/paas"

  name                = "myapp-prod"
  solution_stack_name = "64bit Amazon Linux 2023 v4.x running Python 3.12"
  vpc_id              = module.network.vpc_id
  subnet_ids          = module.network.private_subnet_ids
  alb_subnet_ids      = module.network.public_subnet_ids

  environment_type = "LoadBalanced"
  instance_type    = "t3.small"
  min_instances    = 2
  max_instances    = 6
  app_port         = 5000

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}
```

For local development against this repository, use relative paths
(`source = "../../../../modules/aws/paas"`).

## Finding a solution stack name

Solution stack names change as platforms are revised. List the ones available
in your region and copy one exactly:

```bash
aws elasticbeanstalk list-available-solution-stacks --region af-south-1 \
  --query 'SolutionStacks[?contains(@, `Amazon Linux 2023`)]'
```

## Deploying application code

This module provisions the environment only. Deploy code with the EB CLI or
CI/CD (see the repository's Phase 9 pipelines):

```bash
eb init myapp-prod --region af-south-1
eb use myapp-prod-env
eb deploy
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Application name (1-32 chars) |
| `solution_stack_name` | `string` | required | EB solution stack (see above) |
| `vpc_id` | `string` | required | VPC ID (network module `vpc_id`) |
| `subnet_ids` | `list(string)` | required | Instance subnets (network module `private_subnet_ids`) |
| `alb_subnet_ids` | `list(string)` | `[]` | ALB subnets, required for LoadBalanced (network module `public_subnet_ids`) |
| `environment_type` | `string` | `"LoadBalanced"` | `LoadBalanced` or `SingleInstance` |
| `instance_type` | `string` | `"t3.micro"` | Instance type |
| `min_instances` / `max_instances` | `number` | `2` / `4` | Autoscaling bounds (LoadBalanced only) |
| `app_port` | `number` | `5000` | App port, exported as `PORT` |
| `health_check_path` | `string` | `"/"` | Health check path |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `application_name` | EB application name |
| `environment_name` / `environment_id` | Environment name and ID |
| `endpoint_url` | Environment URL (LoadBalanced) |
| `cname` | Environment CNAME for DNS aliasing |
| `service_role_name` | EB service IAM role name |
| `instance_role_name` | Instance IAM role name |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| aws provider | `~> 6.75` |
