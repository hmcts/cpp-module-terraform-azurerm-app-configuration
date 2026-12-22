resource "azurerm_app_configuration_key" "main" {
  for_each = var.keys

  configuration_store_id = azurerm_app_configuration.main.id
  key                    = each.value.key
  label                  = each.value.label
  type                   = each.value.type
  content_type           = each.value.type == "kv" ? each.value.content_type : null
  value                  = each.value.type == "kv" ? each.value.value : null
  vault_key_reference    = each.value.type == "vault" ? each.value.vault_key_reference : null
  locked                 = each.value.locked
  tags                   = each.value.tags

  # Data-plane writes need the RBAC role to have propagated
  depends_on = [azurerm_role_assignment.main]
}