# terraform-azurerm-app-configuration

Terraform module for [Azure App Configuration](https://learn.microsoft.com/en-us/azure/azure-app-configuration/overview) — a managed service for centralising application settings and feature flags.

The module creates and manages:
- An `azurerm_app_configuration` store (free, developer, standard, or premium SKU)
- Key-value pairs (`azurerm_app_configuration_key`)
- Feature flags with targeting, percentage, and time-window filters (`azurerm_app_configuration_feature`)
- RBAC role assignments scoped to the store, including an optional auto-assignment of _App Configuration Data Owner_ to the deploying principal
- Private endpoints with DNS zone group integration (`azurerm_private_endpoint`)
- Managed identity (system-assigned, user-assigned, or both)
- Customer-managed key (CMK) encryption via Key Vault
- Geo-replicas (standard/premium SKU only)

## Example

```hcl
module "app_configuration" {
  source = "git@github.com:hmcts/cpp-module-terraform-azurerm-app-configuration?ref=main"

  name                = "myapp-appconfig-dev"
  resource_group_name = azurerm_resource_group.main.name
  location            = "uksouth"
  sku                 = "standard"

  local_auth_enabled    = false          # Entra ID (RBAC) only
  public_network_access = "Disabled"

  identity = {
    type = "SystemAssigned"
  }

  keys = {
    db_connection = {
      key          = "Database:ConnectionString"
      label        = "dev"
      type         = "kv"
      value        = "Server=myserver;Database=mydb"
      content_type = "text/plain"
      locked       = false
      tags         = {}
    }
  }

  feature_flags = {
    dark_mode = {
      name        = "dark-mode"
      key         = null
      label       = "dev"
      description = "Enable dark mode UI"
      enabled     = true
      locked      = false
      percentage_filter_value = null
      targeting_filter        = null
      timewindow_filter       = null
      tags                    = {}
    }
  }

  role_assignments = {
    reader = {
      role_definition_name = "App Configuration Data Reader"
      principal_id         = azurerm_user_assigned_identity.app.principal_id
      principal_type       = "ServicePrincipal"
    }
  }

  app_config_private_endpoint = [
    {
      resource_group_name  = azurerm_resource_group.main.name
      subnet_id            = azurerm_subnet.pe.id
      private_dns_zone_ids = [azurerm_private_dns_zone.appconfig.id]
    }
  ]

  tags = {
    environment = "dev"
    project     = "myapp"
  }
}
```

## Azure DevOps pipeline example

An example Azure DevOps pipeline is provided in [example/azure-pipelines.yaml](example/azure-pipelines.yaml).
It uses the `pipelines/terraform-plan-and-apply.yaml` template from
[hmcts/cpp-azure-devops-templates](https://github.com/hmcts/cpp-azure-devops-templates) to run
`plan`/`apply`/`destroy` across the nonlive and live environments. Update the pipeline `name`,
`tfversion` and `planEnvironments` to suit your module.

<!-- BEGIN_TF_DOCS -->
## Requirements

The following requirements are needed by this module:

- <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) (>= 1.5.0)

- <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) (>= 4.0.0, < 5.0.0)

- <a name="requirement_time"></a> [time](#requirement\_time) (>= 0.9.0)

## Providers

The following providers are used by this module:

- <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) (4.81.0)

- <a name="provider_time"></a> [time](#provider\_time) (0.14.2)

## Resources

The following resources are used by this module:

- [azurerm_app_configuration.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/app_configuration) (resource)
- [azurerm_app_configuration_feature.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/app_configuration_feature) (resource)
- [azurerm_app_configuration_key.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/app_configuration_key) (resource)
- [azurerm_private_endpoint.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint) (resource)
- [azurerm_role_assignment.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) (resource)
- [time_sleep.wait_for_rbac_propagation](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) (resource)
- [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) (data source)

## Required Inputs

The following input variables are required:

### <a name="input_name"></a> [name](#input\_name)

Description: Name of the App Configuration store. 5-50 chars, alphanumerics and hyphens, globally unique.

Type: `string`

### <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name)

Description: The name of the resource group in which to create the App Configuration

Type: `string`

## Optional Inputs

The following input variables are optional (have default values):

### <a name="input_app_config_private_endpoint"></a> [app\_config\_private\_endpoint](#input\_app\_config\_private\_endpoint)

Description: Private endpoints to attach to the App Configuration store.

Type:

```hcl
list(object({
    resource_group_name  = string
    subnet_id            = string
    private_dns_zone_ids = list(string)
  }))
```

Default: `[]`

### <a name="input_application"></a> [application](#input\_application)

Description: Application to which the s3 bucket relates

Type: `string`

Default: `""`

### <a name="input_assign_data_owner_to_current_principal"></a> [assign\_data\_owner\_to\_current\_principal](#input\_assign\_data\_owner\_to\_current\_principal)

Description: Grant 'App Configuration Data Owner' to the principal running Terraform so it can write keys/feature flags.

Type: `bool`

Default: `true`

### <a name="input_attribute"></a> [attribute](#input\_attribute)

Description: An attribute of the s3 bucket that makes it unique

Type: `string`

Default: `""`

### <a name="input_costcode"></a> [costcode](#input\_costcode)

Description: Name of theDWP PRJ number (obtained from the project portfolio in TechNow)

Type: `string`

Default: `""`

### <a name="input_data_plane_proxy_authentication_mode"></a> [data\_plane\_proxy\_authentication\_mode](#input\_data\_plane\_proxy\_authentication\_mode)

Description: How ARM data-plane proxy requests are authorised: Local or Pass-through.

Type: `string`

Default: `"Local"`

### <a name="input_data_plane_proxy_private_link_delegation_enabled"></a> [data\_plane\_proxy\_private\_link\_delegation\_enabled](#input\_data\_plane\_proxy\_private\_link\_delegation\_enabled)

Description: Allow ARM data-plane proxy requests to reach a store with public access disabled (private link delegation).

Type: `bool`

Default: `false`

### <a name="input_encryption"></a> [encryption](#input\_encryption)

Description: Customer-managed key encryption. null = Microsoft-managed keys.  
key\_vault\_key\_identifier: Key Vault key URI.  
identity\_client\_id: client ID of the user-assigned identity with get/wrapKey/unwrapKey on the key.

Type:

```hcl
object({
    key_vault_key_identifier = optional(string)
    identity_client_id       = optional(string)
  })
```

Default: `null`

### <a name="input_environment"></a> [environment](#input\_environment)

Description: Environment into which resource is deployed

Type: `string`

Default: `""`

### <a name="input_feature_flags"></a> [feature\_flags](#input\_feature\_flags)

Description: Feature flags to create in the store. The map key is used as the resource identifier; set 'name' to override the actual flag name (required when the key is a composite like 'STE01/my-flag').

Type:

```hcl
map(object({
    name                    = optional(string)
    key                     = optional(string)
    label                   = optional(string)
    description             = optional(string)
    enabled                 = optional(bool, true)
    locked                  = optional(bool, false)
    percentage_filter_value = optional(number)
    tags                    = optional(map(string), {})
    targeting_filter = optional(object({
      default_rollout_percentage = number
      users                      = optional(list(string), [])
      groups = optional(list(object({
        name               = string
        rollout_percentage = number
      })), [])
    }))
    timewindow_filter = optional(object({
      start = optional(string)
      end   = optional(string)
    }))
  }))
```

Default: `{}`

### <a name="input_identity"></a> [identity](#input\_identity)

Description: Managed identity for the store. null = none.  
type: SystemAssigned, UserAssigned or "SystemAssigned, UserAssigned".  
identity\_ids: user-assigned identity resource IDs (required for UserAssigned).

Type:

```hcl
object({
    type         = string
    identity_ids = optional(list(string))
  })
```

Default: `null`

### <a name="input_keys"></a> [keys](#input\_keys)

Description: Key-value pairs to create in the store. The map key is the App Configuration key name (e.g. "App:EnvironmentName").

Type:

```hcl
map(object({
    label               = optional(string)
    type                = optional(string, "kv")
    content_type        = optional(string)
    value               = optional(string)
    vault_key_reference = optional(string)
    locked              = optional(bool, false)
    tags                = optional(map(string), {})
  }))
```

Default: `{}`

### <a name="input_local_auth_enabled"></a> [local\_auth\_enabled](#input\_local\_auth\_enabled)

Description: Allow access keys (connection strings). Set false to force Entra ID (RBAC) only.

Type: `bool`

Default: `true`

### <a name="input_location"></a> [location](#input\_location)

Description: n/a

Type: `string`

Default: `"uksouth"`

### <a name="input_namespace"></a> [namespace](#input\_namespace)

Description: Namespace, which could be an organization name or abbreviation, e.g. 'eg' or 'cp'

Type: `string`

Default: `""`

### <a name="input_owner"></a> [owner](#input\_owner)

Description: Name of the project or sqaud within the PDU which manages the resource. May be a persons name or email also

Type: `string`

Default: `""`

### <a name="input_public_network_access"></a> [public\_network\_access](#input\_public\_network\_access)

Description: Public network access: Enabled, Disabled, or null to let Azure decide (Disabled automatically when a private endpoint exists).

Type: `string`

Default: `null`

### <a name="input_purge_protection_enabled"></a> [purge\_protection\_enabled](#input\_purge\_protection\_enabled)

Description: Enable purge protection. Ignored on the free SKU. Cannot be disabled once enabled.

Type: `bool`

Default: `false`

### <a name="input_replicas"></a> [replicas](#input\_replicas)

Description: Geo-replicas (standard/premium SKU). Each needs a unique name and a location different from the store.

Type:

```hcl
list(object({
    name     = string
    location = string
  }))
```

Default: `[]`

### <a name="input_role_assignments"></a> [role\_assignments](#input\_role\_assignments)

Description: Role assignments scoped to the store, keyed by an arbitrary name.

Type:

```hcl
map(object({
    role_definition_name                   = string
    principal_id                           = string
    principal_type                         = optional(string)
    description                            = optional(string)
    condition                              = optional(string)
    condition_version                      = optional(string)
    skip_service_principal_aad_check       = optional(bool, false)
    delegated_managed_identity_resource_id = optional(string)
  }))
```

Default: `{}`

### <a name="input_sku"></a> [sku](#input\_sku)

Description: SKU of the store: free, developer, standard or premium.

Type: `string`

Default: `"standard"`

### <a name="input_soft_delete_retention_days"></a> [soft\_delete\_retention\_days](#input\_soft\_delete\_retention\_days)

Description: Days deleted stores are retained (1-7). Ignored on the free SKU.

Type: `number`

Default: `7`

### <a name="input_tags"></a> [tags](#input\_tags)

Description: A mapping of tags to assign to the resource.

Type: `map(string)`

Default: `{}`

## Outputs

The following outputs are exported:

### <a name="output_data_plane_proxy_authentication_mode"></a> [data\_plane\_proxy\_authentication\_mode](#output\_data\_plane\_proxy\_authentication\_mode)

Description: Data-plane proxy authentication mode.

### <a name="output_data_plane_proxy_private_link_delegation_enabled"></a> [data\_plane\_proxy\_private\_link\_delegation\_enabled](#output\_data\_plane\_proxy\_private\_link\_delegation\_enabled)

Description: Whether data-plane proxy private link delegation is enabled.

### <a name="output_encryption"></a> [encryption](#output\_encryption)

Description: Encryption (CMK) configuration, or null.

### <a name="output_endpoint"></a> [endpoint](#output\_endpoint)

Description: Data-plane endpoint, e.g. https://<name>.azconfig.io.

### <a name="output_feature_flag_ids"></a> [feature\_flag\_ids](#output\_feature\_flag\_ids)

Description: Map of input key => feature flag resource ID.

### <a name="output_feature_flags"></a> [feature\_flags](#output\_feature\_flags)

Description: Feature flags created, keyed by the input map key.

### <a name="output_id"></a> [id](#output\_id)

Description: Resource ID of the App Configuration store.

### <a name="output_identity"></a> [identity](#output\_identity)

Description: Identity block (type, identity\_ids, principal\_id, tenant\_id), or null.

### <a name="output_identity_principal_id"></a> [identity\_principal\_id](#output\_identity\_principal\_id)

Description: Principal ID of the system-assigned identity, or null.

### <a name="output_identity_tenant_id"></a> [identity\_tenant\_id](#output\_identity\_tenant\_id)

Description: Tenant ID of the system-assigned identity, or null.

### <a name="output_key_ids"></a> [key\_ids](#output\_key\_ids)

Description: Map of input key => key-value resource ID.

### <a name="output_keys"></a> [keys](#output\_keys)

Description: Key-values created, keyed by the input map key.

### <a name="output_local_auth_enabled"></a> [local\_auth\_enabled](#output\_local\_auth\_enabled)

Description: Whether access-key authentication is enabled.

### <a name="output_location"></a> [location](#output\_location)

Description: Region of the store.

### <a name="output_name"></a> [name](#output\_name)

Description: Name of the App Configuration store.

### <a name="output_primary_read_connection_string"></a> [primary\_read\_connection\_string](#output\_primary\_read\_connection\_string)

Description: Primary read connection string.

### <a name="output_primary_read_key"></a> [primary\_read\_key](#output\_primary\_read\_key)

Description: Primary read key object (id, secret, connection\_string).

### <a name="output_primary_write_connection_string"></a> [primary\_write\_connection\_string](#output\_primary\_write\_connection\_string)

Description: Primary write connection string.

### <a name="output_primary_write_key"></a> [primary\_write\_key](#output\_primary\_write\_key)

Description: Primary write key object (id, secret, connection\_string).

### <a name="output_private_endpoints"></a> [private\_endpoints](#output\_private\_endpoints)

Description: Private endpoints with id, name, private IP and DNS configs.

### <a name="output_public_network_access"></a> [public\_network\_access](#output\_public\_network\_access)

Description: Public network access setting.

### <a name="output_purge_protection_enabled"></a> [purge\_protection\_enabled](#output\_purge\_protection\_enabled)

Description: Whether purge protection is enabled.

### <a name="output_replicas"></a> [replicas](#output\_replicas)

Description: Replicas with id, name, location and endpoint, keyed by replica name.

### <a name="output_resource"></a> [resource](#output\_resource)

Description: Full azurerm\_app\_configuration resource object (sensitive: includes access keys).

### <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name)

Description: Resource group of the store.

### <a name="output_role_assignment_ids"></a> [role\_assignment\_ids](#output\_role\_assignment\_ids)

Description: Map of input key => role assignment ID.

### <a name="output_secondary_read_connection_string"></a> [secondary\_read\_connection\_string](#output\_secondary\_read\_connection\_string)

Description: Secondary read connection string.

### <a name="output_secondary_read_key"></a> [secondary\_read\_key](#output\_secondary\_read\_key)

Description: Secondary read key object (id, secret, connection\_string).

### <a name="output_secondary_write_connection_string"></a> [secondary\_write\_connection\_string](#output\_secondary\_write\_connection\_string)

Description: Secondary write connection string.

### <a name="output_secondary_write_key"></a> [secondary\_write\_key](#output\_secondary\_write\_key)

Description: Secondary write key object (id, secret, connection\_string).

### <a name="output_sku"></a> [sku](#output\_sku)

Description: SKU of the store.

### <a name="output_soft_delete_retention_days"></a> [soft\_delete\_retention\_days](#output\_soft\_delete\_retention\_days)

Description: Soft-delete retention in days.

### <a name="output_tags"></a> [tags](#output\_tags)

Description: Tags on the store.
<!-- END_TF_DOCS -->

## Contributing

We use pre-commit hooks for validating the terraform format and maintaining the documentation automatically.
Install it with:

```shell
$ brew install pre-commit terraform-docs
$ pre-commit install
```

If you add a new hook make sure to run it against all files:
```shell
$ pre-commit run --all-files
```
