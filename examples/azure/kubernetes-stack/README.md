# Azure Kubernetes Stack Example

An AKS-based application stack on Azure: network module (VNet, subnets, NSGs,
NAT gateway), monitoring module (Log Analytics workspace), and the kubernetes
module (AKS cluster with Azure CNI, system-assigned identity, workload
identity).

## Usage

```bash
cd examples/azure/kubernetes-stack
terraform init -backend=false
terraform apply -var-file=environments/dev.tfvars

# Configure kubectl (command also printed as an output):
az aks get-credentials --resource-group myapp-dev-rg --name myapp-dev
kubectl get nodes
```

## Environments

| File | Nodes | Autoscaler |
|---|---|---|
| `environments/dev.tfvars` | 1 x Standard_B2s | off |
| `environments/staging.tfvars` | 2-4 x Standard_B2ms | on |
| `environments/prod.tfvars` | 3-10 x Standard_D2s_v5 | on |

Remote state works exactly as in `../vm-stack`: bootstrap the storage account
with `../state-bootstrap`, then
`terraform init -backend-config=environments/dev.backend.hcl`.

## Notes

- Cluster logs and metrics flow to the stack's Log Analytics workspace
  (`log_analytics_workspace_id` wiring in `main.tf`).
- Nodes run in the private subnet with outbound access via the NAT gateway.
- The `oidc_issuer_url` output feeds workload identity federation for
  pod-level Azure RBAC.
- AKS charges per cluster per hour — keep dev clusters destroyed when not in
  use.
