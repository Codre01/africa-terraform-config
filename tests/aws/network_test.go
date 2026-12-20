package aws_test

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/aws/aws-sdk-go-v2/aws"
	awsconfig "github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/ec2"
	"github.com/aws/aws-sdk-go-v2/service/ec2/types"
	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// awsCredentialsPresent reports whether AWS credentials appear to be
// configured (env vars, profile, or the shared credentials file). Tests skip
// cleanly when they are absent so `go test ./...` is safe to run anywhere.
func awsCredentialsPresent() bool {
	if os.Getenv("AWS_ACCESS_KEY_ID") != "" || os.Getenv("AWS_PROFILE") != "" {
		return true
	}
	home, err := os.UserHomeDir()
	if err != nil {
		return false
	}
	for _, f := range []string{".aws/credentials", ".aws/config"} {
		if _, err := os.Stat(filepath.Join(home, f)); err == nil {
			return true
		}
	}
	return false
}

func testRegion() string {
	if r := os.Getenv("TF_VAR_region"); r != "" {
		return r
	}
	return "af-south-1"
}

func ec2Client(t *testing.T, region string) *ec2.Client {
	t.Helper()
	cfg, err := awsconfig.LoadDefaultConfig(context.Background(), awsconfig.WithRegion(region))
	require.NoError(t, err)
	return ec2.NewFromConfig(cfg)
}

func TestAwsNetworkModule(t *testing.T) {
	if !awsCredentialsPresent() {
		t.Skip("AWS credentials not configured; skipping deployment test")
	}

	region := testRegion()
	name := strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../fixtures/aws-network",
		Vars: map[string]interface{}{
			"name":   name,
			"region": region,
		},
		NoColor: true,
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	vpcID := terraform.Output(t, terraformOptions, "vpc_id")
	require.NotEmpty(t, vpcID)

	assert.Len(t, terraform.OutputList(t, terraformOptions, "public_subnet_ids"), 2,
		"expected 2 public subnets across 2 AZs")
	assert.Len(t, terraform.OutputList(t, terraformOptions, "private_subnet_ids"), 2,
		"expected 2 private subnets across 2 AZs")
	assert.Len(t, terraform.OutputList(t, terraformOptions, "database_subnet_ids"), 2,
		"expected 2 database subnets across 2 AZs")
	assert.Len(t, terraform.OutputList(t, terraformOptions, "nat_gateway_ids"), 1,
		"single_nat_gateway = true should create exactly 1 NAT gateway")

	// Verify against the AWS API, not just Terraform outputs.
	client := ec2Client(t, region)
	ctx := context.Background()

	vpcOut, err := client.DescribeVpcs(ctx, &ec2.DescribeVpcsInput{VpcIds: []string{vpcID}})
	require.NoError(t, err)
	require.Len(t, vpcOut.Vpcs, 1)

	// DNS support/hostnames are VPC attributes, not fields on the Vpc type.
	for _, attr := range []string{"enableDnsSupport", "enableDnsHostnames"} {
		attrOut, err := client.DescribeVpcAttribute(ctx, &ec2.DescribeVpcAttributeInput{
			VpcId:     aws.String(vpcID),
			Attribute: types.VpcAttributeName(attr),
		})
		require.NoError(t, err)
		var enabled bool
		switch attr {
		case "enableDnsSupport":
			enabled = aws.ToBool(attrOut.EnableDnsSupport.Value)
		case "enableDnsHostnames":
			enabled = aws.ToBool(attrOut.EnableDnsHostnames.Value)
		}
		assert.True(t, enabled, "VPC attribute %s must be enabled", attr)
	}

	subnetOut, err := client.DescribeSubnets(ctx, &ec2.DescribeSubnetsInput{
		Filters: []types.Filter{
			{Name: aws.String("vpc-id"), Values: []string{vpcID}},
		},
	})
	require.NoError(t, err)
	assert.Len(t, subnetOut.Subnets, 6, "expected 6 subnets total (2 AZs x 3 tiers)")

	publicCount := 0
	for _, s := range subnetOut.Subnets {
		if aws.ToBool(s.MapPublicIpOnLaunch) {
			publicCount++
		}
	}
	assert.Equal(t, 2, publicCount, "only the public tier subnets should map public IPs")

	for _, out := range []string{"web_security_group_id", "app_security_group_id", "database_security_group_id"} {
		assert.NotEmpty(t, terraform.Output(t, terraformOptions, out), out+" must not be empty")
	}
}

func TestAwsNetworkModulePerAzNat(t *testing.T) {
	if !awsCredentialsPresent() {
		t.Skip("AWS credentials not configured; skipping deployment test")
	}

	region := testRegion()
	name := strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../fixtures/aws-network",
		Vars: map[string]interface{}{
			"name":               name,
			"region":             region,
			"single_nat_gateway": false,
		},
		NoColor: true,
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	assert.Len(t, terraform.OutputList(t, terraformOptions, "nat_gateway_ids"), 2,
		"single_nat_gateway = false should create one NAT gateway per AZ")
}
