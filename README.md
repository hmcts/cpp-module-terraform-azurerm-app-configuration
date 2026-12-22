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

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >=1.2.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 3.19.1 |

## Resources

| Name | Type |
|------|------|
| [azurerm_app_configuration.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/app_configuration) | resource |
| [azurerm_app_configuration_key.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/app_configuration_key) | resource |
| [azurerm_app_configuration_feature.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/app_configuration_feature) | resource |
| [azurerm_role_assignment.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_private_endpoint.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint) | resource |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_name"></a> [name](#input\_name) | Name of the App Configuration store. 5–50 chars, alphanumerics and hyphens, globally unique. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | The name of the resource group in which to create the App Configuration. | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the store. | `string` | `"uksouth"` | no |
| <a name="input_sku"></a> [sku](#input\_sku) | SKU of the store: `free`, `developer`, `standard`, or `premium`. | `string` | `"standard"` | no |
| <a name="input_local_auth_enabled"></a> [local\_auth\_enabled](#input\_local\_auth\_enabled) | Allow access-key (connection string) authentication. Set `false` to enforce Entra ID (RBAC) only. | `bool` | `true` | no |
| <a name="input_public_network_access"></a> [public\_network\_access](#input\_public\_network\_access) | Public network access: `Enabled`, `Disabled`, or `null` (Azure decides — automatically `Disabled` when a private endpoint exists). | `string` | `null` | no |
| <a name="input_purge_protection_enabled"></a> [purge\_protection\_enabled](#input\_purge\_protection\_enabled) | Enable purge protection. Ignored on the free SKU. Cannot be disabled once enabled. | `bool` | `false` | no |
| <a name="input_soft_delete_retention_days"></a> [soft\_delete\_retention\_days](#input\_soft\_delete\_retention\_days) | Days deleted stores are retained (1–7). Ignored on the free SKU. | `number` | `7` | no |
| <a name="input_data_plane_proxy_authentication_mode"></a> [data\_plane\_proxy\_authentication\_mode](#input\_data\_plane\_proxy\_authentication\_mode) | How ARM data-plane proxy requests are authorised: `Local` or `Pass-through`. | `string` | `"Local"` | no |
| <a name="input_data_plane_proxy_private_link_delegation_enabled"></a> [data\_plane\_proxy\_private\_link\_delegation\_enabled](#input\_data\_plane\_proxy\_private\_link\_delegation\_enabled) | Allow ARM data-plane proxy requests to reach a store with public access disabled (private link delegation). | `bool` | `false` | no |
| <a name="input_identity"></a> [identity](#input\_identity) | Managed identity block. `null` = none. `type`: `SystemAssigned`, `UserAssigned`, or `"SystemAssigned, UserAssigned"`. `identity_ids` required for `UserAssigned`. | `object({ type = string, identity_ids = optional(list(string)) })` | `null` | no |
| <a name="input_encryption"></a> [encryption](#input\_encryption) | Customer-managed key encryption. `null` = Microsoft-managed keys. Requires a managed identity on the store. | `object({ key_vault_key_identifier = optional(string), identity_client_id = optional(string) })` | `null` | no |
| <a name="input_replicas"></a> [replicas](#input\_replicas) | Geo-replicas (standard/premium SKU only). Each entry needs a unique `name` and a `location` different from the store. | `list(object({ name = string, location = string }))` | `[]` | no |
| <a name="input_assign_data_owner_to_current_principal"></a> [assign\_data\_owner\_to\_current\_principal](#input\_assign\_data\_owner\_to\_current\_principal) | Grant `App Configuration Data Owner` to the principal running Terraform so it can write keys and feature flags via Entra ID. | `bool` | `true` | no |
| <a name="input_role_assignments"></a> [role\_assignments](#input\_role\_assignments) | RBAC role assignments scoped to the store, keyed by an arbitrary name. | `map(object({...}))` | `{}` | no |
| <a name="input_keys"></a> [keys](#input\_keys) | Key-value pairs to create in the store, keyed by an arbitrary name. Each entry supports `key`, `label`, `type` (`kv` or `vault`), `value`, `content_type`, `vault_key_reference`, `locked`, and `tags`. | `map(object({...}))` | `{}` | no |
| <a name="input_feature_flags"></a> [feature\_flags](#input\_feature\_flags) | Feature flags to create in the store, keyed by an arbitrary name. Supports `name`, `key`, `label`, `description`, `enabled`, `locked`, `percentage_filter_value`, `targeting_filter`, `timewindow_filter`, and `tags`. | `map(object({...}))` | `{}` | no |
| <a name="input_app_config_private_endpoint"></a> [app\_config\_private\_endpoint](#input\_app\_config\_private\_endpoint) | List of private endpoints to attach to the store. Each entry requires `resource_group_name`, `subnet_id`, and `private_dns_zone_ids`. | `list(object({...}))` | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | A mapping of tags to assign to the resource. | `map(string)` | `{}` | no |
| <a name="input_namespace"></a> [namespace](#input\_namespace) | Namespace, which could be an organization name or abbreviation, e.g. `eg` or `cp`. | `string` | `""` | no |
| <a name="input_costcode"></a> [costcode](#input\_costcode) | DWP PRJ number (obtained from the project portfolio in TechNow). | `string` | `""` | no |
| <a name="input_owner"></a> [owner](#input\_owner) | Name of the project or squad within the PDU which manages the resource. | `string` | `""` | no |
| <a name="input_application"></a> [application](#input\_application) | Application to which this configuration store relates. | `string` | `""` | no |
| <a name="input_attribute"></a> [attribute](#input\_attribute) | An attribute of the store that makes it unique. | `string` | `""` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment into which the resource is deployed. | `string` | `""` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_id"></a> [id](#output\_id) | Resource ID of the App Configuration store. |
| <a name="output_name"></a> [name](#output\_name) | Name of the App Configuration store. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Resource group of the store. |
| <a name="output_location"></a> [location](#output\_location) | Region of the store. |
| <a name="output_sku"></a> [sku](#output\_sku) | SKU of the store. |
| <a name="output_endpoint"></a> [endpoint](#output\_endpoint) | Data-plane endpoint, e.g. `https://<name>.azconfig.io`. |
| <a name="output_local_auth_enabled"></a> [local\_auth\_enabled](#output\_local\_auth\_enabled) | Whether access-key authentication is enabled. |
| <a name="output_public_network_access"></a> [public\_network\_access](#output\_public\_network\_access) | Public network access setting. |
| <a name="output_purge_protection_enabled"></a> [purge\_protection\_enabled](#output\_purge\_protection\_enabled) | Whether purge protection is enabled. |
| <a name="output_soft_delete_retention_days"></a> [soft\_delete\_retention\_days](#output\_soft\_delete\_retention\_days) | Soft-delete retention in days. |
| <a name="output_data_plane_proxy_authentication_mode"></a> [data\_plane\_proxy\_authentication\_mode](#output\_data\_plane\_proxy\_authentication\_mode) | Data-plane proxy authentication mode. |
| <a name="output_data_plane_proxy_private_link_delegation_enabled"></a> [data\_plane\_proxy\_private\_link\_delegation\_enabled](#output\_data\_plane\_proxy\_private\_link\_delegation\_enabled) | Whether data-plane proxy private link delegation is enabled. |
| <a name="output_tags"></a> [tags](#output\_tags) | Tags on the store. |
| <a name="output_resource"></a> [resource](#output\_resource) | Full `azurerm_app_configuration` resource object (sensitive — includes access keys). |
| <a name="output_identity"></a> [identity](#output\_identity) | Identity block (type, identity\_ids, principal\_id, tenant\_id), or `null`. |
| <a name="output_identity_principal_id"></a> [identity\_principal\_id](#output\_identity\_principal\_id) | Principal ID of the system-assigned identity, or `null`. |
| <a name="output_identity_tenant_id"></a> [identity\_tenant\_id](#output\_identity\_tenant\_id) | Tenant ID of the system-assigned identity, or `null`. |
| <a name="output_encryption"></a> [encryption](#output\_encryption) | CMK encryption configuration, or `null`. |
| <a name="output_replicas"></a> [replicas](#output\_replicas) | Replicas with `id`, `name`, `location`, and `endpoint`, keyed by replica name. |
| <a name="output_primary_read_key"></a> [primary\_read\_key](#output\_primary\_read\_key) | Primary read key object (`id`, `secret`, `connection_string`). Sensitive. `null` when `local_auth_enabled = false`. |
| <a name="output_primary_write_key"></a> [primary\_write\_key](#output\_primary\_write\_key) | Primary write key object. Sensitive. `null` when `local_auth_enabled = false`. |
| <a name="output_secondary_read_key"></a> [secondary\_read\_key](#output\_secondary\_read\_key) | Secondary read key object. Sensitive. `null` when `local_auth_enabled = false`. |
| <a name="output_secondary_write_key"></a> [secondary\_write\_key](#output\_secondary\_write\_key) | Secondary write key object. Sensitive. `null` when `local_auth_enabled = false`. |
| <a name="output_primary_read_connection_string"></a> [primary\_read\_connection\_string](#output\_primary\_read\_connection\_string) | Primary read connection string. Sensitive. |
| <a name="output_primary_write_connection_string"></a> [primary\_write\_connection\_string](#output\_primary\_write\_connection\_string) | Primary write connection string. Sensitive. |
| <a name="output_secondary_read_connection_string"></a> [secondary\_read\_connection\_string](#output\_secondary\_read\_connection\_string) | Secondary read connection string. Sensitive. |
| <a name="output_secondary_write_connection_string"></a> [secondary\_write\_connection\_string](#output\_secondary\_write\_connection\_string) | Secondary write connection string. Sensitive. |
| <a name="output_keys"></a> [keys](#output\_keys) | Key-values created, keyed by the input map key (`id`, `key`, `label`, `type`). |
| <a name="output_key_ids"></a> [key\_ids](#output\_key\_ids) | Map of input key → key-value resource ID. |
| <a name="output_feature_flags"></a> [feature\_flags](#output\_feature\_flags) | Feature flags created, keyed by the input map key (`id`, `name`, `key`, `label`, `enabled`). |
| <a name="output_feature_flag_ids"></a> [feature\_flag\_ids](#output\_feature\_flag\_ids) | Map of input key → feature flag resource ID. |
| <a name="output_private_endpoints"></a> [private\_endpoints](#output\_private\_endpoints) | Private endpoints with `id`, `name`, `private_ip_address`, `network_interface`, and `custom_dns_configs`. |
| <a name="output_role_assignment_ids"></a> [role\_assignment\_ids](#output\_role\_assignment\_ids) | Map of input key → role assignment ID. |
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
