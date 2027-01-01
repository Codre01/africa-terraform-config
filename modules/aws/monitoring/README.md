# AWS Monitoring Module

Account-level monitoring and auditing baseline for AWS stacks: a multi-region
CloudTrail trail (S3 + CloudWatch Logs), optional GuardDuty, an SNS alarm
topic, and optional baseline CloudWatch alarms plus a dashboard that wire into
the compute-vm and database module outputs.

## Features

- **CloudTrail** (default on): multi-region trail with global service events,
  log file validation, management events (all read/write), delivered to a
  dedicated encrypted, versioned, public-access-blocked S3 bucket and a
  CloudWatch log group (90-day retention default)
- **GuardDuty** (opt-in): threat detection detector with 15-minute finding
  publishing
- **Alarm topic**: SNS topic that CloudWatch alarms can publish to, with
  optional email subscription
- **Baseline alarms** (created per resource identifier passed in):
  ALB target 5xx errors, ASG CPU > 80%, RDS CPU > threshold, RDS free storage
  below threshold — all publishing to the alarm topic
- **Dashboard**: one CloudWatch dashboard with a widget per configured
  resource, created only when at least one identifier is provided

## Usage

```hcl
provider "aws" {
  region = "af-south-1" # Cape Town — nearest AWS region to Nigeria
}

module "monitoring" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/aws/monitoring"

  name = "myapp-prod"

  enable_guardduty        = true
  alarm_notification_email = "ops@example.com"

  # Wire in resources from other modules for baseline alarms + dashboard:
  alb_arn_suffix        = module.compute.alb_arn_suffix
  asg_name              = module.compute.asg_name
  db_instance_identifier = module.database.identifier

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}
```

For local development against this repository, use relative paths
(`source = "../../../../modules/aws/monitoring"`).

## Notes

- CloudTrail is a per-region trail here; `is_multi_region_trail = true` means
  it also captures events from other regions, so deploy it once per account,
  not once per region.
- GuardDuty and the trail incur ongoing costs; both are easy to disable via
  variables for ephemeral environments.
- The email subscription requires confirmation from the inbox before
  notifications flow.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Name prefix (1-32 chars) |
| `enable_cloudtrail` | `bool` | `true` | Multi-region CloudTrail trail |
| `cloudtrail_log_retention_days` | `number` | `90` | CloudWatch log group retention |
| `enable_guardduty` | `bool` | `false` | GuardDuty detector |
| `alarm_notification_email` | `string` | `null` | Email subscriber for the alarm topic |
| `alb_arn_suffix` | `string` | `null` | From compute-vm `alb_arn_suffix`; enables ALB alarm/widget |
| `asg_name` | `string` | `null` | From compute-vm `asg_name`; enables ASG alarm/widget |
| `db_instance_identifier` | `string` | `null` | From database `identifier`; enables RDS alarms/widgets |
| `rds_cpu_threshold` | `number` | `80` | RDS CPU alarm threshold (%) |
| `rds_free_storage_threshold_bytes` | `number` | `5367709120` | RDS free storage alarm threshold (5 GiB) |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `cloudtrail_arn` | Trail ARN (null when disabled) |
| `cloudtrail_bucket_name` | S3 bucket holding trail logs |
| `cloudtrail_log_group_name` | CloudWatch log group name |
| `guardduty_detector_id` | Detector ID (null when disabled) |
| `alarm_topic_arn` | SNS topic ARN for alarm notifications |
| `dashboard_name` | Dashboard name (null when no identifiers given) |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| aws provider | `~> 6.75` |
