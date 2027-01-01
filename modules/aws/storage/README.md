# AWS Storage Module (S3)

Secure-by-default S3 bucket for application data: versioning enabled,
server-side encryption on, and all four public access block settings enforced.
Bucket names are derived as `<name>-<AWS account ID>` so callers never need
globally-unique names.

## Features

- Versioning enabled (protects against accidental deletion/overwrite)
- Server-side encryption: S3-managed keys (AES256) by default, or a customer
  KMS key via `kms_key_id`
- All four public access block settings enabled — the bucket cannot be made
  public by accident
- Bucket policy denies all non-TLS requests (encryption in transit enforced)
- `force_destroy` off by default so production data survives `terraform destroy`

## Usage

```hcl
provider "aws" {
  region = "af-south-1" # Cape Town — nearest AWS region to Nigeria
}

module "storage" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/aws/storage"

  name = "myapp-prod-uploads" # becomes myapp-prod-uploads-<account ID>

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}
```

For local development against this repository, use relative paths
(`source = "../../../../modules/aws/storage"`).

## Wiring into compute modules

Grant applications access by attaching an IAM policy scoped to
`module.storage.bucket_arn` (and `${module.storage.bucket_arn}/*` for objects)
to the compute module's instance role — via `additional_policy_arns` on
compute-vm, or an IRSA role for EKS. Pass `module.storage.bucket_name` or
`bucket_regional_domain_name` to the application as configuration.

Private subnets reach S3 without crossing the internet when the network
module's free S3 gateway endpoint is enabled (default).

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Bucket name prefix (lowercase, 3-50 chars) |
| `force_destroy` | `bool` | `false` | Delete bucket even when non-empty |
| `kms_key_id` | `string` | `null` | KMS key for aws:kms encryption; null = AES256 |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `bucket_name` | Full bucket name |
| `bucket_id` | Bucket ID |
| `bucket_arn` | Bucket ARN for IAM policies |
| `bucket_regional_domain_name` | Regional domain name for app configuration |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| aws provider | `~> 6.75` |
