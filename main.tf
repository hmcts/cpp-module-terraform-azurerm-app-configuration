data "azurerm_client_config" "current" {}

resource "azurerm_app_configuration" "main" {
  name                                             = var.name
  resource_group_name                              = var.resource_group_name
  location                                         = var.location
  sku                                              = var.sku
  data_plane_proxy_authentication_mode             = var.data_plane_proxy_authentication_mode
  data_plane_proxy_private_link_delegation_enabled = var.data_plane_proxy_private_link_delegation_enabled
  local_auth_enabled                               = var.local_auth_enabled
  soft_delete_retention_days                       = local.supports_soft_delete ? var.soft_delete_retention_days : null
  purge_protection_enabled                         = local.supports_soft_delete ? var.purge_protection_enabled : null
  public_network_access                            = var.public_network_access

  tags = var.tags

  dynamic "identity" {
    for_each = local.identity_enabled ? [var.identity] : []
    content {
      type         = identity.value.type
      identity_ids = identity.value.identity_ids
    }
  }

  dynamic "replica" {
    for_each = var.replicas
    content {
      name     = replica.value.name
      location = replica.value.location
    }
  }
  dynamic "encryption" {
    for_each = local.encryption_enabled ? [var.encryption] : []
    content {
      key_vault_key_identifier = encryption.value.key_vault_key_identifier
      identity_client_id       = encryption.value.identity_client_id
    }
  }
  lifecycle {
    precondition {
      condition     = !local.encryption_enabled || local.identity_enabled
      error_message = "encryption requires an identity block (SystemAssigned and/or UserAssigned)."
    }
    precondition {
      condition     = length(var.replicas) == 0 || contains(["standard", "premium"], lower(var.sku))
      error_message = "replicas are only supported on the standard and premium SKUs."
    }
  }
}

resource "azurerm_role_assignment" "main" {
  for_each = local.role_assignments

  scope                                  = azurerm_app_configuration.main.id
  role_definition_name                   = each.value.role_definition_name
  principal_id                           = each.value.principal_id
  principal_type                         = each.value.principal_type
  description                            = each.value.description
  condition                              = each.value.condition
  condition_version                      = each.value.condition_version
  skip_service_principal_aad_check       = each.value.skip_service_principal_aad_check
  delegated_managed_identity_resource_id = each.value.delegated_managed_identity_resource_id
}

# Azure RBAC takes 1–2 minutes to propagate after the role assignment resource is
# created. Without this delay, data-plane writes (keys, feature flags) fail with
# an access-denied error even though the assignment exists in ARM.
resource "time_sleep" "wait_for_rbac_propagation" {
  depends_on      = [azurerm_role_assignment.main]
  create_duration = "90s"
}

resource "azurerm_private_endpoint" "main" {
  for_each = { for idx, pe in var.app_config_private_endpoint : idx => pe }

  name                = "${var.name}-pe-${each.key}"
  resource_group_name = each.value.resource_group_name
  location            = var.location
  subnet_id           = each.value.subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "${var.name}-psc-${each.key}"
    private_connection_resource_id = azurerm_app_configuration.main.id
    subresource_names              = ["configurationStores"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "private-dns-zone-group-${each.key}"
    private_dns_zone_ids = each.value.private_dns_zone_ids
  }

  provisioner "local-exec" {
    command = "sleep ${local.post_private_endpoint_sleep_duration}"
  }

}
