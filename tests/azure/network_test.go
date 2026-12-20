package azure_test

import (
	"os"
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// azureCredentialsPresent reports whether Azure credentials appear to be
// configured for the azurerm provider (service principal env vars or OIDC).
// Tests skip cleanly when they are absent so `go test ./...` is safe anywhere.
func azureCredentialsPresent() bool {
	if os.Getenv("ARM_SUBSCRIPTION_ID") == "" {
		return false
	}
	return os.Getenv("ARM_CLIENT_SECRET") != "" ||
		os.Getenv("ARM_CLIENT_ID") != "" ||
		os.Getenv("ARM_USE_OIDC") == "true" ||
		os.Getenv("ARM_USE_CLI") == "true"
}

func testLocation() string {
	if l := os.Getenv("TF_VAR_location"); l != "" {
		return l
	}
	return "southafricanorth"
}

func TestAzureNetworkModule(t *testing.T) {
	if !azureCredentialsPresent() {
		t.Skip("Azure credentials not configured; skipping deployment test")
	}

	name := strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../fixtures/azure-network",
		Vars: map[string]interface{}{
			"name":     name,
			"location": testLocation(),
		},
		NoColor: true,
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	rgName := terraform.Output(t, terraformOptions, "resource_group_name")
	assert.Equal(t, name+"-rg", rgName)

	vnetID := terraform.Output(t, terraformOptions, "vnet_id")
	require.NotEmpty(t, vnetID)
	assert.Contains(t, vnetID, "resourceGroups/"+rgName, "VNet must live in the module resource group")

	// Three tiered subnets, each in the same VNet.
	for _, out := range []string{"public_subnet_id", "private_subnet_id", "database_subnet_id"} {
		subnetID := terraform.Output(t, terraformOptions, out)
		require.NotEmpty(t, subnetID, out+" must not be empty")
		assert.Contains(t, subnetID, terraform.Output(t, terraformOptions, "vnet_name"),
			out+" must belong to the module VNet")
	}

	// Baseline NSGs and the NAT gateway (enabled by default) must exist.
	assert.NotEmpty(t, terraform.Output(t, terraformOptions, "app_nsg_id"))
	assert.NotEmpty(t, terraform.Output(t, terraformOptions, "nat_gateway_id"),
		"enable_nat_gateway defaults to true")
}

func TestAzureNetworkModuleNoNat(t *testing.T) {
	if !azureCredentialsPresent() {
		t.Skip("Azure credentials not configured; skipping deployment test")
	}

	name := strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../fixtures/azure-network",
		Vars: map[string]interface{}{
			"name":               name,
			"location":           testLocation(),
			"enable_nat_gateway": false,
		},
		NoColor: true,
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	assert.Empty(t, terraform.Output(t, terraformOptions, "nat_gateway_id"),
		"enable_nat_gateway = false should produce no NAT gateway")
}
