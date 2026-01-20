resource "azurerm_monitor_data_collection_endpoint" "dce" {
  for_each = var.config
  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
}
