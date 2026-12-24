output "subscription_id" {
  value = data.azurerm_subscription.current.subscription_id
}

output "resource_group_name" {
  value = azurerm_resource_group.test.name
}

output "app_configuration_name" {
  value = module.app_configuration.name
}

output "app_configuration_id" {
  value = module.app_configuration.id
}

output "app_configuration_endpoint" {
  value = module.app_configuration.endpoint
}

output "app_configuration_sku" {
  value = module.app_configuration.sku
}

output "app_configuration_public_network_access" {
  value = module.app_configuration.public_network_access
}

output "keys" {
  value = module.app_configuration.keys
}

output "feature_flags" {
  value = module.app_configuration.feature_flags
}

output "role_assignment_ids" {
  value = module.app_configuration.role_assignment_ids
}

output "private_endpoints" {
  description = "Private endpoints created for the App Configuration store."
  value       = module.app_configuration.private_endpoints
}

output "private_dns_zone_id" {
  description = "Private DNS zone (privatelink.azconfig.io) used for endpoint DNS registration."
  value       = azurerm_private_dns_zone.appconfig.id
}
