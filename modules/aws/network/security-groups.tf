# Three-tier security group baseline:
#   web      -> receives HTTP/HTTPS from var.web_ingress_cidrs
#   app      -> receives var.app_port from the web tier only
#   database -> receives var.db_port from the app tier only

resource "aws_security_group" "web" {
  name        = "${var.name}-web"
  description = "Web tier: HTTP/HTTPS ingress from allowed CIDRs"
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    # The web tier is the public entry point; sources are restricted by
    # var.web_ingress_cidrs (default "0.0.0.0/0", override per deployment).
    # tfsec:ignore:aws-ec2-no-public-ingress-sgr -- intentional web tier, see above.
    cidr_blocks = var.web_ingress_cidrs
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    # tfsec:ignore:aws-ec2-no-public-ingress-sgr -- see the HTTP rule above.
    cidr_blocks = var.web_ingress_cidrs
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    # Outbound via the NAT gateway is required for patching and package
    # downloads; the database tier's egress can be removed in a wrapper for
    # strict setups.
    # tfsec:ignore:aws-ec2-no-public-egress-sgr -- intentional outbound, see above.
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.tags, { Name = "${var.name}-web" })
}

resource "aws_security_group" "app" {
  name        = "${var.name}-app"
  description = "Application tier: app port from the web tier only"
  vpc_id      = aws_vpc.this.id

  ingress {
    description     = "App port from web tier"
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    # Outbound via the NAT gateway (patching, package downloads); restrict in
    # a wrapper for strict setups.
    # tfsec:ignore:aws-ec2-no-public-egress-sgr -- intentional outbound, see above.
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.tags, { Name = "${var.name}-app" })
}

resource "aws_security_group" "database" {
  name        = "${var.name}-database"
  description = "Database tier: db port from the app tier only"
  vpc_id      = aws_vpc.this.id

  ingress {
    description     = "DB port from app tier"
    from_port       = var.db_port
    to_port         = var.db_port
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    # Outbound via the NAT gateway; remove this rule in a wrapper for
    # isolated database tiers.
    # tfsec:ignore:aws-ec2-no-public-egress-sgr -- intentional outbound, see above.
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.tags, { Name = "${var.name}-database" })
}
