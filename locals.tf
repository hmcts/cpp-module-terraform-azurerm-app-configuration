locals {
  # Identity block is rendered only when a type is supplied
  identity_enabled = var.identity != null

  # Encryption (CMK) needs a managed identity on the store
  encryption_enabled = var.encryption != null

  # Soft delete / purge protection are not supported on the free SKU
  supports_soft_delete = lower(var.sku) != "free"

  # Built-in role names for the data plane
  data_owner_role_name = "App Configuration Data Owner"

  post_private_endpoint_sleep_duration = "60s"

  # Auto role assignment for the deploying principal (needed to write keys/features via Entra ID)
  current_principal_role_assignment = var.assign_data_owner_to_current_principal ? {
    "__current_principal_data_owner" = {
      role_definition_name                   = local.data_owner_role_name
      principal_id                           = data.azurerm_client_config.current.object_id
      principal_type                         = null
      description                            = "Allows the Terraform principal to manage keys and feature flags."
      condition                              = null
      condition_version                      = null
      skip_service_principal_aad_check       = false
      delegated_managed_identity_resource_id = null
    }
  } : {}

  role_assignments = merge(local.current_principal_role_assignment, var.role_assignments)

}
