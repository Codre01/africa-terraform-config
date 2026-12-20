# Two complete regional stacks. single_nat_gateway keeps the example's cost
# down; production stacks would run per-AZ NAT gateways in the primary region.
module "network_primary" {
  source = "../../../modules/aws/network"

  providers = { aws = aws.primary }

  name               = "${var.name}-primary"
  single_nat_gateway = true
  tags               = var.tags
}

module "compute_primary" {
  source = "../../../modules/aws/compute-vm"

  providers = { aws = aws.primary }

  name                  = "${var.name}-primary"
  vpc_id                = module.network_primary.vpc_id
  subnet_ids            = module.network_primary.private_subnet_ids
  alb_subnet_ids        = module.network_primary.public_subnet_ids
  app_security_group_id = module.network_primary.app_security_group_id
  web_security_group_id = module.network_primary.web_security_group_id

  app_port          = var.app_port
  health_check_path = var.health_check_path
  instance_type     = var.instance_type

  tags = var.tags
}

module "network_failover" {
  source = "../../../modules/aws/network"

  providers = { aws = aws.failover }

  name               = "${var.name}-failover"
  single_nat_gateway = true
  tags               = var.tags
}

module "compute_failover" {
  source = "../../../modules/aws/compute-vm"

  providers = { aws = aws.failover }

  name                  = "${var.name}-failover"
  vpc_id                = module.network_failover.vpc_id
  subnet_ids            = module.network_failover.private_subnet_ids
  alb_subnet_ids        = module.network_failover.public_subnet_ids
  app_security_group_id = module.network_failover.app_security_group_id
  web_security_group_id = module.network_failover.web_security_group_id

  app_port          = var.app_port
  health_check_path = var.health_check_path
  instance_type     = var.instance_type

  tags = var.tags
}

# --- DNS failover (optional, enabled when domain_name is set) ---
# Route 53 is global, so these resources use the default provider.
resource "aws_route53_zone" "this" {
  count = var.domain_name == null ? 0 : 1

  name    = var.domain_name
  comment = "Managed by the africa-terraform-config aws/multi-region example"

  tags = var.tags
}

resource "aws_route53_health_check" "primary" {
  count = var.domain_name == null ? 0 : 1

  fqdn              = module.compute_primary.alb_dns_name
  port              = 80
  type              = "HTTP"
  resource_path     = var.health_check_path
  failure_threshold = 3
  request_interval  = 30
  measure_latency   = true

  tags = var.tags
}

resource "aws_route53_record" "primary" {
  count = var.domain_name == null ? 0 : 1

  zone_id         = aws_route53_zone.this[0].zone_id
  name            = "app"
  type            = "A"
  set_identifier  = "primary"
  health_check_id = aws_route53_health_check.primary[0].id

  failover_routing_policy {
    type = "PRIMARY"
  }

  alias {
    name                   = module.compute_primary.alb_dns_name
    zone_id                = module.compute_primary.alb_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "failover" {
  count = var.domain_name == null ? 0 : 1

  zone_id        = aws_route53_zone.this[0].zone_id
  name           = "app"
  type           = "A"
  set_identifier = "failover"

  failover_routing_policy {
    type = "SECONDARY"
  }

  alias {
    name                   = module.compute_failover.alb_dns_name
    zone_id                = module.compute_failover.alb_zone_id
    evaluate_target_health = true
  }
}
