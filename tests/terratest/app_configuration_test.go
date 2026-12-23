package test

import (
	"path/filepath"
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	test_structure "github.com/gruntwork-io/terratest/modules/test-structure"
	"github.com/stretchr/testify/assert"
)

func TestTerraformAzureAppConfigurationWithKeysFeatureFlagsAndPrivateEndpoint(t *testing.T) {
	t.Parallel()

	copyRoot := test_structure.CopyTerraformFolderToTemp(t, "../..", ".")
	terraformDir := filepath.Join(copyRoot, "example")
	planFilePath := filepath.Join(terraformDir, "plan_app_configuration.out")

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: terraformDir,
		Upgrade:      true,
		VarFiles:     []string{"for_terratest.tfvars"},
		PlanFilePath: planFilePath,
	})

	terraform.InitAndPlanAndShowWithStruct(t, terraformOptions)
	defer terraform.Destroy(t, terraformOptions)

	terraform.InitAndApply(t, terraformOptions)

	storeName          := terraform.Output(t, terraformOptions, "app_configuration_name")
	storeEndpoint      := terraform.Output(t, terraformOptions, "app_configuration_endpoint")
	storeSku           := terraform.Output(t, terraformOptions, "app_configuration_sku")
	storePublicAccess  := terraform.Output(t, terraformOptions, "app_configuration_public_network_access")
	keysOutput         := terraform.OutputMap(t, terraformOptions, "keys")
	featureFlagsOutput := terraform.OutputMap(t, terraformOptions, "feature_flags")
	roleAssignmentIds  := terraform.OutputMap(t, terraformOptions, "role_assignment_ids")
	privateEndpoints   := terraform.OutputMap(t, terraformOptions, "private_endpoints")
	privateDnsZoneId   := terraform.Output(t, terraformOptions, "private_dns_zone_id")

	// Store assertions
	assert.NotEmpty(t, storeName)
	assert.NotEmpty(t, storeEndpoint)
	assert.Equal(t, "standard", storeSku)
	assert.Equal(t, "Enabled", storePublicAccess)

	// Key-value assertions — reachable via public endpoint (no PE attached)
	assert.Len(t, keysOutput, 2)
	assert.Contains(t, keysOutput, "Database:ConnectionString")
	assert.Contains(t, keysOutput, "Api:Timeout")

	// Feature flag assertions
	assert.Len(t, featureFlagsOutput, 2)
	assert.Contains(t, featureFlagsOutput, "dark-mode")
	assert.Contains(t, featureFlagsOutput, "beta-ui")

	// Role assignment: Data Owner auto-assigned to the deploying principal
	assert.NotEmpty(t, roleAssignmentIds)
	assert.Contains(t, roleAssignmentIds, "__current_principal_data_owner")

	// No PE when public_network_access = "Enabled" (servicebus pattern)
	assert.Empty(t, privateEndpoints)

	// DNS zone is always provisioned in the example (supports both public and private modes)
	assert.NotEmpty(t, privateDnsZoneId)
}
