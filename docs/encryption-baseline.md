# Encryption Baseline

Audit of encryption at rest and in transit across every module, as enforced in
code (E) or provided as a platform default (P). Last reviewed: Phase 6.

## AWS

| Module | At rest | In transit | Notes |
|---|---|---|---|
| `network` | — | — | No data stores; VPC flow logs not enabled (see recommendations) |
| `compute-vm` | **E** — gp3 root volumes encrypted in the launch template | **E** — IMDSv2 enforced; ALB serves HTTP unless `certificate_arn` is set | Set `certificate_arn` for HTTPS termination at the ALB |
| `kubernetes` | **P** — EKS control plane and node volumes encrypted by AWS | **P** — API server endpoint TLS | Add a KMS key + `encryption_config` for envelope encryption of secrets if required by compliance |
| `paas` | **P** — Elastic Beanstalk manages volume encryption | **P** — platform load balancer | Configure HTTPS listener in the EB console/`.ebextensions` for production |
| `database` | **E** — `storage_encrypted = true` always | **P** — RDS supports SSL; not forced by default | Force SSL via a custom parameter group (`rds.force_ssl`) for compliance workloads |
| `storage` | **E** — SSE always on (AES256 or KMS) | **E** — bucket policy denies all non-TLS requests | — |
| `monitoring` | **E** — CloudTrail bucket AES256 + versioning | **P** — AWS service endpoints | — |

## Azure

| Module | At rest | In transit | Notes |
|---|---|---|---|
| `network` | — | — | No data stores |
| `compute-vm` | **P** — Azure encrypts OS/data disks with platform-managed keys | **P** — load balancer passes TCP through; app terminates TLS | Add `encryption_at_host_enabled` for compliance workloads; terminate TLS at the app or put Application Gateway in front |
| `kubernetes` | **P** — AKS encrypts etcd and node disks by default | **P** — API server TLS | Microsoft Defender for Containers via the monitoring module adds runtime threat detection |
| `paas` | **P** — App Service storage encrypted by Microsoft | **E** — `https_only = true` on the web app | — |
| `database` | **P** — flexible server storage encrypted by Microsoft | **P** — SSL supported; enforce per connection string | Require SSL in app connection strings (`sslmode=require`) |
| `storage` | **P** — Microsoft-managed keys by default | **E** — `min_tls_version = "TLS1_2"`, `https_traffic_only_enabled = true` | Add customer-managed keys via `customer_managed_key` block for compliance workloads |
| `monitoring` | **P** — Log Analytics data encrypted by Microsoft | **P** — ingestion over HTTPS | — |

## Recommendations (beyond current defaults)

1. **AWS compute-vm**: always set `certificate_arn` in production so the ALB
   redirects HTTP to HTTPS.
2. **AWS database**: create a custom parameter group forcing SSL
   (`rds.force_ssl = 1`) for regulated workloads.
3. **AWS kubernetes**: add KMS envelope encryption for secrets if handling
   regulated data.
4. **Azure compute-vm**: put Application Gateway or Azure Front Door in front
   for TLS termination and WAF rather than terminating TLS on each VM.
5. **Both clouds**: enable VPC/VNet flow logs (AWS: `aws_flow_log`; Azure:
   NSG flow logs via the monitoring module's workspace) for network
   forensics — tracked as a future enhancement.
