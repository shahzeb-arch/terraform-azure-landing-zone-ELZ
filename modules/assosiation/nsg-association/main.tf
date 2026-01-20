data "azurerm_network_security_group" "nsg" {
    for_each = var.config
  name                = each.value.network_security_group_name
  resource_group_name = each.value.resource_group_name
  
}


resource "azurerm_network_interface_security_group_association" "nsgassoc" {
    for_each = var.config
  network_interface_id      = each.value.network_interface_id
  network_security_group_id = data.azurerm_network_security_group.nsg[each.key].id
}