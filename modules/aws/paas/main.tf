data "aws_region" "current" {}

locals {
  tags = merge(var.tags, { Region = data.aws_region.current.region })

  common_settings = [
    { namespace = "aws:ec2:vpc", name = "VPCId", value = var.vpc_id, resource = "" },
    { namespace = "aws:ec2:vpc", name = "Subnets", value = join(",", var.subnet_ids), resource = "" },
    { namespace = "aws:ec2:vpc", name = "AssociatePublicIpAddress", value = "false", resource = "" },
    { namespace = "aws:elasticbeanstalk:environment", name = "EnvironmentType", value = var.environment_type, resource = "" },
    { namespace = "aws:elasticbeanstalk:environment", name = "ServiceRole", value = aws_iam_role.service.name, resource = "" },
    { namespace = "aws:ec2:instances", name = "InstanceTypes", value = var.instance_type, resource = "" },
    { namespace = "aws:ec2:instances", name = "IamInstanceProfile", value = aws_iam_instance_profile.ec2.name, resource = "" },
    { namespace = "aws:elasticbeanstalk:application:environment", name = "PORT", value = tostring(var.app_port), resource = "" },
    { namespace = "aws:elasticbeanstalk:application", name = "Application Healthcheck URL", value = var.health_check_path, resource = "" },
    { namespace = "aws:elasticbeanstalk:healthreporting:system", name = "SystemType", value = "enhanced", resource = "" },
  ]

  load_balanced_settings = var.environment_type == "LoadBalanced" ? [
    { namespace = "aws:ec2:vpc", name = "ELBSubnets", value = join(",", var.alb_subnet_ids), resource = "" },
    { namespace = "aws:autoscaling:asg", name = "MinSize", value = tostring(var.min_instances), resource = "" },
    { namespace = "aws:autoscaling:asg", name = "MaxSize", value = tostring(var.max_instances), resource = "" },
  ] : []
}

resource "aws_elastic_beanstalk_application" "this" {
  name        = var.name
  description = "Application ${var.name}, managed by the africa-terraform-config paas module"

  tags = local.tags
}

# Service role: assumed by Elastic Beanstalk itself to manage the environment.
data "aws_iam_policy_document" "service_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["elasticbeanstalk.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "service" {
  name               = "${var.name}-eb-service"
  assume_role_policy = data.aws_iam_policy_document.service_assume_role.json

  tags = local.tags
}

resource "aws_iam_role_policy_attachment" "service_health" {
  role       = aws_iam_role.service.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkEnhancedHealth"
}

resource "aws_iam_role_policy_attachment" "service_managed_updates" {
  role       = aws_iam_role.service.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkManagedUpdatesCustomerRolePolicy"
}

# EC2 instance role: assumed by the environment's instances.
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2" {
  name               = "${var.name}-eb-ec2"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = local.tags
}

resource "aws_iam_role_policy_attachment" "ec2_web_tier" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkWebTier"
}

resource "aws_iam_role_policy_attachment" "ec2_worker_tier" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkWorkerTier"
}

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.name}-eb-ec2"
  role = aws_iam_role.ec2.name

  tags = local.tags
}

resource "aws_elastic_beanstalk_environment" "this" {
  name                = "${var.name}-env"
  application         = aws_elastic_beanstalk_application.this.name
  solution_stack_name = var.solution_stack_name
  tier                = "WebServer"

  dynamic "setting" {
    for_each = concat(local.common_settings, local.load_balanced_settings)

    content {
      namespace = setting.value.namespace
      name      = setting.value.name
      value     = setting.value.value
      resource  = setting.value.resource
    }
  }

  tags = local.tags
}
