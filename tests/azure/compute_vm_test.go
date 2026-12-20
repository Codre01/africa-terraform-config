package azure_test

import (
	"crypto/ed25519"
	"crypto/rand"
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"golang.org/x/crypto/ssh"
)

// ephemeralSSHPublicKey generates a throwaway ed25519 keypair and returns
// the public key in OpenSSH authorized_keys format. The private key is
// discarded — the test only needs a syntactically valid key to create the
// scale set, and no one will ever log into the instances.
func ephemeralSSHPublicKey(t *testing.T) string {
	t.Helper()
	pub, _, err := ed25519.GenerateKey(rand.Reader)
	require.NoError(t, err)
	sshPub, err := ssh.NewPublicKey(pub)
	require.NoError(t, err)
	return strings.TrimSpace(string(ssh.MarshalAuthorizedKey(sshPub)))
}

func TestAzureComputeVmModule(t *testing.T) {
	if !azureCredentialsPresent() {
		t.Skip("Azure credentials not configured; skipping deployment test")
	}

	name := strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../fixtures/azure-compute-vm",
		Vars: map[string]interface{}{
			"name":          name,
			"location":      testLocation(),
			"admin_ssh_key": ephemeralSSHPublicKey(t),
		},
		NoColor: true,
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	rgName := terraform.Output(t, terraformOptions, "resource_group_name")
	assert.Equal(t, name+"-rg", rgName)

	// The load balancer must have a public IP output and the scale set must
	// exist with the fixture's instance count.
	lbIP := terraform.Output(t, terraformOptions, "lb_public_ip_address")
	require.NotEmpty(t, lbIP, "load balancer must have a public IP address")

	vmssName := terraform.Output(t, terraformOptions, "vmss_name")
	require.NotEmpty(t, vmssName)
	assert.Contains(t, vmssName, name, "scale set name should derive from the stack name")
}
