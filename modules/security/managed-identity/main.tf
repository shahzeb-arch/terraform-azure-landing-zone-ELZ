resource "azurerm_user_assigned_identity" "uami" {
    for_each = var.config
  location            = each.value.location
  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  tags                = each.value.tags
}