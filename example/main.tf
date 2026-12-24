data "azurerm_subscription" "current" {}

resource "azurerm_resource_group" "test" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "test" {
  name                = var.vnet_name
  location            = azurerm_resource_group.test.location
  resource_group_name = azurerm_resource_group.test.name
  address_space       = ["10.0.0.0/16"]
  tags                = var.tags
}

resource "azurerm_subnet" "test" {
  name                                          = "example-subnet"
  resource_group_name                           = azurerm_resource_group.test.name
  virtual_network_name                          = azurerm_virtual_network.test.name
  address_prefixes                              = ["10.0.1.0/24"]
  private_link_service_network_policies_enabled = false
  private_endpoint_network_policies             = "Disabled"
}

# Private DNS zone for App Configuration; used for private endpoint DNS registration
resource "azurerm_private_dns_zone" "appconfig" {
  name                = "privatelink.azconfig.io"
  resource_group_name = azurerm_resource_group.test.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "appconfig" {
  name                  = "vnet-link-${azurerm_resource_group.test.name}"
  resource_group_name   = azurerm_resource_group.test.name
  private_dns_zone_name = azurerm_private_dns_zone.appconfig.name
  virtual_network_id    = azurerm_virtual_network.test.id
}

module "app_configuration" {
  source = "../"

  name                = var.name
  resource_group_name = azurerm_resource_group.test.name
  location            = var.location
  sku                 = var.sku
  tags                = var.tags

  public_network_access                  = var.public_network_access
  assign_data_owner_to_current_principal = var.assign_data_owner_to_current_principal

  keys          = var.keys
  feature_flags = var.feature_flags

  app_config_private_endpoint = var.public_network_access == "Enabled" ? [] : [
    {
      resource_group_name  = azurerm_resource_group.test.name
      subnet_id            = azurerm_subnet.test.id
      private_dns_zone_ids = [azurerm_private_dns_zone.appconfig.id]
    }
  ]
}
