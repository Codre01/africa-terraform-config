package aws_test

import (
	"context"
	"strings"
	"testing"

	"github.com/aws/aws-sdk-go-v2/aws"
	awsconfig "github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/autoscaling"
	"github.com/aws/aws-sdk-go-v2/service/elasticloadbalancingv2"
	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestAwsComputeVmModule(t *testing.T) {
	if !awsCredentialsPresent() {
		t.Skip("AWS credentials not configured; skipping deployment test")
	}

	region := testRegion()
	name := strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../fixtures/aws-compute-vm",
		Vars: map[string]interface{}{
			"name":   name,
			"region": region,
		},
		NoColor: true,
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	albDnsName := terraform.Output(t, terraformOptions, "alb_dns_name")
	require.NotEmpty(t, albDnsName)
	asgName := terraform.Output(t, terraformOptions, "asg_name")
	require.NotEmpty(t, asgName)

	cfg, err := awsconfig.LoadDefaultConfig(context.Background(), awsconfig.WithRegion(region))
	require.NoError(t, err)
	ctx := context.Background()

	// The ALB must exist, be internet-facing, and reach the active state.
	elbv2 := elasticloadbalancingv2.NewFromConfig(cfg)
	lbOut, err := elbv2.DescribeLoadBalancers(ctx, &elasticloadbalancingv2.DescribeLoadBalancersInput{
		LoadBalancerArns: []string{terraform.Output(t, terraformOptions, "alb_arn")},
	})
	require.NoError(t, err)
	require.Len(t, lbOut.LoadBalancers, 1)
	assert.Equal(t, "internet-facing", string(lbOut.LoadBalancers[0].Scheme))
	assert.Equal(t, "active", string(lbOut.LoadBalancers[0].State.Code))

	// The ASG must exist with the desired capacity from the fixture.
	autoscalingClient := autoscaling.NewFromConfig(cfg)
	asgOut, err := autoscalingClient.DescribeAutoScalingGroups(ctx, &autoscaling.DescribeAutoScalingGroupsInput{
		AutoScalingGroupNames: []string{asgName},
	})
	require.NoError(t, err)
	require.Len(t, asgOut.AutoScalingGroups, 1)
	assert.Equal(t, int32(1), aws.ToInt32(asgOut.AutoScalingGroups[0].DesiredCapacity))
	assert.Equal(t, int32(1), aws.ToInt32(asgOut.AutoScalingGroups[0].MinSize))
	assert.Equal(t, int32(1), aws.ToInt32(asgOut.AutoScalingGroups[0].MaxSize))
}
