#--------------------------------------------------------------------
# Feature flags
#--------------------------------------------------------------------
resource "azurerm_app_configuration_feature" "main" {
  for_each = var.feature_flags

  configuration_store_id  = azurerm_app_configuration.main.id
  name                    = each.value.name != null ? each.value.name : each.key
  key                     = each.value.key
  label                   = each.value.label
  description             = each.value.description
  enabled                 = each.value.enabled
  locked                  = each.value.locked
  percentage_filter_value = each.value.percentage_filter_value
  tags                    = each.value.tags

  dynamic "targeting_filter" {
    for_each = each.value.targeting_filter == null ? [] : [each.value.targeting_filter]
    content {
      default_rollout_percentage = targeting_filter.value.default_rollout_percentage
      users                      = targeting_filter.value.users

      dynamic "groups" {
        for_each = targeting_filter.value.groups
        content {
          name               = groups.value.name
          rollout_percentage = groups.value.rollout_percentage
        }
      }
    }
  }

  dynamic "timewindow_filter" {
    for_each = each.value.timewindow_filter == null ? [] : [each.value.timewindow_filter]
    content {
      start = timewindow_filter.value.start
      end   = timewindow_filter.value.end
    }
  }

  lifecycle {
    ignore_changes = [enabled]
  }

  depends_on = [time_sleep.wait_for_rbac_propagation, azurerm_private_endpoint.main]
}
