module "network" {
  source = "../../../modules/aws/network"

  name               = var.name
  az_count           = var.az_count
  single_nat_gateway = var.single_nat_gateway
  app_port           = var.app_port

  tags = var.tags
}

module "compute" {
  source = "../../../modules/aws/compute-vm"

  name                  = var.name
  vpc_id                = module.network.vpc_id
  subnet_ids            = module.network.private_subnet_ids
  alb_subnet_ids        = module.network.public_subnet_ids
  app_security_group_id = module.network.app_security_group_id
  web_security_group_id = module.network.web_security_group_id

  instance_type     = var.instance_type
  min_size          = var.min_size
  desired_capacity  = var.desired_capacity
  max_size          = var.max_size
  app_port          = var.app_port
  health_check_path = var.health_check_path

  tags = var.tags
}

module "database" {
  source = "../../../modules/aws/database"

  name                = "${var.name}-db"
  database_subnet_ids = module.network.database_subnet_ids
  security_group_id   = module.network.database_security_group_id

  engine              = "postgres"
  instance_class      = var.db_instance_class
  multi_az            = var.db_multi_az
  deletion_protection = var.db_deletion_protection
  skip_final_snapshot = var.db_skip_final_snapshot

  tags = var.tags
}

module "storage" {
  source = "../../../modules/aws/storage"

  name = "${var.name}-uploads"

  tags = var.tags
}

module "monitoring" {
  source = "../../../modules/aws/monitoring"

  name = var.name

  enable_cloudtrail        = var.enable_cloudtrail
  enable_guardduty         = var.enable_guardduty
  alarm_notification_email = var.alarm_notification_email

  # Wire the stack's resources into baseline alarms + dashboard:
  alb_arn_suffix         = module.compute.alb_arn_suffix
  asg_name               = module.compute.asg_name
  db_instance_identifier = module.database.identifier

  tags = var.tags
}
