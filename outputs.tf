#====================================================================
# Store
#====================================================================
output "id" {
  description = "Resource ID of the App Configuration store."
  value       = azurerm_app_configuration.main.id
}

output "name" {
  description = "Name of the App Configuration store."
  value       = azurerm_app_configuration.main.name
}

output "resource_group_name" {
  description = "Resource group of the store."
  value       = azurerm_app_configuration.main.resource_group_name
}

output "location" {
  description = "Region of the store."
  value       = azurerm_app_configuration.main.location
}

output "sku" {
  description = "SKU of the store."
  value       = azurerm_app_configuration.main.sku
}

output "endpoint" {
  description = "Data-plane endpoint, e.g. https://<name>.azconfig.io."
  value       = azurerm_app_configuration.main.endpoint
}

output "local_auth_enabled" {
  description = "Whether access-key authentication is enabled."
  value       = azurerm_app_configuration.main.local_auth_enabled
}

output "public_network_access" {
  description = "Public network access setting."
  value       = azurerm_app_configuration.main.public_network_access
}

output "purge_protection_enabled" {
  description = "Whether purge protection is enabled."
  value       = azurerm_app_configuration.main.purge_protection_enabled
}

output "soft_delete_retention_days" {
  description = "Soft-delete retention in days."
  value       = azurerm_app_configuration.main.soft_delete_retention_days
}

output "data_plane_proxy_authentication_mode" {
  description = "Data-plane proxy authentication mode."
  value       = azurerm_app_configuration.main.data_plane_proxy_authentication_mode
}

output "data_plane_proxy_private_link_delegation_enabled" {
  description = "Whether data-plane proxy private link delegation is enabled."
  value       = azurerm_app_configuration.main.data_plane_proxy_private_link_delegation_enabled
}

output "tags" {
  description = "Tags on the store."
  value       = azurerm_app_configuration.main.tags
}

output "resource" {
  description = "Full azurerm_app_configuration resource object (sensitive: includes access keys)."
  value       = azurerm_app_configuration.main
  sensitive   = true
}

#====================================================================
# Identity
#====================================================================
output "identity" {
  description = "Identity block (type, identity_ids, principal_id, tenant_id), or null."
  value       = try(azurerm_app_configuration.main.identity[0], null)
}

output "identity_principal_id" {
  description = "Principal ID of the system-assigned identity, or null."
  value       = try(azurerm_app_configuration.main.identity[0].principal_id, null)
}

output "identity_tenant_id" {
  description = "Tenant ID of the system-assigned identity, or null."
  value       = try(azurerm_app_configuration.main.identity[0].tenant_id, null)
}

#====================================================================
# Encryption & replicas
#====================================================================
output "encryption" {
  description = "Encryption (CMK) configuration, or null."
  value       = try(azurerm_app_configuration.main.encryption[0], null)
}

output "replicas" {
  description = "Replicas with id, name, location and endpoint, keyed by replica name."
  value = {
    for r in azurerm_app_configuration.main.replica : r.name => {
      id       = r.id
      name     = r.name
      location = r.location
      endpoint = r.endpoint
    }
  }
}

#====================================================================
# Access keys (sensitive) - null when local_auth_enabled = false
#====================================================================
output "primary_read_key" {
  description = "Primary read key object (id, secret, connection_string)."
  value       = try(azurerm_app_configuration.main.primary_read_key[0], null)
  sensitive   = true
}

output "primary_write_key" {
  description = "Primary write key object (id, secret, connection_string)."
  value       = try(azurerm_app_configuration.main.primary_write_key[0], null)
  sensitive   = true
}

output "secondary_read_key" {
  description = "Secondary read key object (id, secret, connection_string)."
  value       = try(azurerm_app_configuration.main.secondary_read_key[0], null)
  sensitive   = true
}

output "secondary_write_key" {
  description = "Secondary write key object (id, secret, connection_string)."
  value       = try(azurerm_app_configuration.main.secondary_write_key[0], null)
  sensitive   = true
}

output "primary_read_connection_string" {
  description = "Primary read connection string."
  value       = try(azurerm_app_configuration.main.primary_read_key[0].connection_string, null)
  sensitive   = true
}

output "primary_write_connection_string" {
  description = "Primary write connection string."
  value       = try(azurerm_app_configuration.main.primary_write_key[0].connection_string, null)
  sensitive   = true
}

output "secondary_read_connection_string" {
  description = "Secondary read connection string."
  value       = try(azurerm_app_configuration.main.secondary_read_key[0].connection_string, null)
  sensitive   = true
}

output "secondary_write_connection_string" {
  description = "Secondary write connection string."
  value       = try(azurerm_app_configuration.main.secondary_write_key[0].connection_string, null)
  sensitive   = true
}

#====================================================================
# Child resources
#====================================================================
output "keys" {
  description = "Key-values created, keyed by the input map key."
  value = {
    for k, v in azurerm_app_configuration_key.main : k => {
      id    = v.id
      key   = v.key
      label = v.label
      type  = v.type
    }
  }
}

output "key_ids" {
  description = "Map of input key => key-value resource ID."
  value       = { for k, v in azurerm_app_configuration_key.main : k => v.id }
}

output "feature_flags" {
  description = "Feature flags created, keyed by the input map key."
  value = {
    for k, v in azurerm_app_configuration_feature.main : k => {
      id      = v.id
      name    = v.name
      key     = v.key
      label   = v.label
      enabled = v.enabled
    }
  }
}

output "feature_flag_ids" {
  description = "Map of input key => feature flag resource ID."
  value       = { for k, v in azurerm_app_configuration_feature.main : k => v.id }
}

output "private_endpoints" {
  description = "Private endpoints with id, name, private IP and DNS configs."
  value = {
    for k, v in azurerm_private_endpoint.main : k => {
      id                 = v.id
      name               = v.name
      private_ip_address = try(v.private_service_connection[0].private_ip_address, null)
      network_interface  = v.network_interface
      custom_dns_configs = v.custom_dns_configs
    }
  }
}


output "role_assignment_ids" {
  description = "Map of input key => role assignment ID."
  value       = { for k, v in azurerm_role_assignment.main : k => v.id }
}


