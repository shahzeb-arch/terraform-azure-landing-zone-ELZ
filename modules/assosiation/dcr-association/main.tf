data "azurerm_monitor_data_collection_rule" "dcr" {
  for_each = {
    for k, v in var.config :
    k => v
    if v.data_collection_rule != null
  }

  name                = each.value.data_collection_rule.name
  resource_group_name = each.value.data_collection_rule.resource_group_name
}

resource "azurerm_monitor_data_collection_rule_association" "linux" {
  for_each = var.config

  name                    = "dcr-linux"
  target_resource_id      = azurerm_linux_virtual_machine.linux_vm[each.key].id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.dcr[each.key].id
}
