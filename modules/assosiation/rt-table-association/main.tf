data "azurerm_subnet" "subnet" {
  for_each = var.subnets_with_route_table

  name                 = each.key
  virtual_network_name = "" 
  resource_group_name  = "" 
  
}

resource "azurerm_subnet_route_table_association" "vnet" {
  for_each = var.subnets_with_route_table

  route_table_id = each.value
  subnet_id      = data.azurerm_subnet.subnet[each.key].id
}