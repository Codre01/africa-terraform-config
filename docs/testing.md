# Testing

The test suites use [Terratest](https://terratest.gruntwork.io/) to deploy the
modules into real cloud accounts and assert on the results — both on
Terraform outputs and on the cloud APIs themselves.

## What exists

| Suite | File | Deploys | Asserts |
|---|---|---|---|
| AWS network | `tests/aws/network_test.go` | `modules/aws/network` (2 AZs, single NAT) | VPC DNS settings, 6 subnets, public-IP mapping, 1 NAT gateway, tiered security groups — via the EC2 API |
| AWS network (per-AZ NAT) | `tests/aws/network_test.go` | same fixture with `single_nat_gateway = false` | 2 NAT gateways, one per AZ |
| AWS compute-vm | `tests/aws/compute_vm_test.go` | network + `modules/aws/compute-vm` | ALB scheme/state via the ELBv2 API, ASG desired/min/max via the Auto Scaling API |
| Azure network | `tests/azure/network_test.go` | `modules/azure/network` | resource group, VNet membership of all 3 subnets, NSGs, NAT gateway on/off |
| Azure compute-vm | `tests/azure/compute_vm_test.go` | network + `modules/azure/compute-vm` | load balancer public IP, scale set naming (ephemeral SSH key generated per run) |

Fixtures live in `tests/fixtures/<name>/main.tf` and source the modules by
relative path, so tests always exercise the current module code.

## Running locally

Prerequisites: Go (see `tests/go.mod`), Terraform (see `.terraform-version`),
and cloud credentials.

```bash
cd tests

# AWS — uses your default AWS credential chain (env vars, profile, ~/.aws):
go test ./aws/... -v -timeout 45m

# Azure — service principal env vars (ARM_CLIENT_ID, ARM_CLIENT_SECRET,
# ARM_SUBSCRIPTION_ID, ARM_TENANT_ID) or Azure CLI auth (ARM_USE_CLI=true):
go test ./azure/... -v -timeout 45m

# Override the region (defaults: af-south-1 / southafricanorth):
TF_VAR_region=eu-west-1 go test ./aws/... -v
```

Without credentials every test **skips cleanly**, so `go test ./...` is safe
to run anywhere (this is what CI does on pull requests).

**Cost warning:** these tests create real, billable resources (NAT gateways,
ALB, EC2/VMSS instances, public IPs). A full run costs a few dollars and takes
10-30 minutes. Every test destroys its resources on completion (`defer
terraform.Destroy`), but if a test is killed mid-run, log into the console
and delete the leftover resource groups / VPCs manually. Test resources are
tagged `Environment = "test"`, `Project = "africa-terraform-config"`,
`Owner = "terratest"` and named with a unique `terratest-*` prefix.

## CI behavior

`.github/workflows/test.yml`:

- **On every PR** (touching `tests/**` or `modules/**`): `go build`,
  `go vet`, and `go test` — the deployment tests skip without credentials, so
  this verifies compilation and the skip logic without spending money.
- **On manual dispatch** (`workflow_dispatch`): the full deployment suites
  run against real accounts using OIDC federation. This is deliberate:
  deployment tests need a **write-capable** cloud role, which must never be
  available to an untrusted PR.

To enable the manual integration jobs, set these repository variables (the
cloud-side setup mirrors `docs/ci-cd.md`, but with write permissions):

| Variable | Purpose |
|---|---|
| `AWS_TEST_ROLE_ARN` | IAM role for AWS deployment tests (write access) |
| `AWS_TEST_REGION` | optional, defaults to `af-south-1` |
| `AZURE_TEST_CLIENT_ID` | app registration client ID (Contributor on a **dedicated test subscription**) |
| `AZURE_TEST_TENANT_ID` | tenant ID |
| `AZURE_TEST_SUBSCRIPTION_ID` | subscription ID |

Use a **dedicated test subscription/account** for integration runs — never
production. The Azure role should be scoped to a resource group or
subscription used only for testing.

## Coverage

Generate the current coverage matrix with:

```bash
./scripts/test-coverage.sh --markdown
```

Current state:

| Module | Tests | Example | Docs |
|---|---|---|---|
| aws/compute-vm | yes | yes | yes |
| aws/database | — | yes | yes |
| aws/kubernetes | — | yes | yes |
| aws/monitoring | — | yes | yes |
| aws/network | yes | yes | yes |
| aws/paas | — | — | yes |
| aws/storage | — | yes | yes |
| azure/compute-vm | yes | yes | yes |
| azure/database | — | yes | yes |
| azure/kubernetes | — | yes | yes |
| azure/monitoring | — | yes | yes |
| azure/network | yes | yes | yes |
| azure/paas | — | yes | yes |
| azure/storage | — | yes | yes |

Phase 10 covers the network and compute modules per the plan; database,
storage, kubernetes, monitoring, and paas suites are natural follow-ups.
Example stacks are validated by CI (`fmt`/`validate`/`tflint`/tfsec) but not
deployed by terratest — they compose the tested modules.

## Adding a test

1. Create `tests/fixtures/<cloud>-<module>/main.tf` that sources the module
   with minimal, cheap settings and outputs everything the test asserts on.
2. Add `tests/<cloud>/<module>_test.go`: skip when credentials are absent,
   use `random.UniqueId()` for names, `defer terraform.Destroy`, and assert
   on both outputs and the cloud API where practical.
3. Run `go test ./<cloud>/... -v` locally with credentials to confirm, then
   check `./scripts/test-coverage.sh` picks the module up.
