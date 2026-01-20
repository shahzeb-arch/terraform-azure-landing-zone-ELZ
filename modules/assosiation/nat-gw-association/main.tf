data "azurerm_subnet" "subnet" {
  for_each = var.subnet_with_nat_gateway

  name                 = each.key
  virtual_network_name = "" 
  resource_group_name  = "" 
  
}



resource "azurerm_subnet_nat_gateway_association" "nat_gw" {
  for_each = var.subnet_with_nat_gateway

  nat_gateway_id = each.value
  subnet_id      = data.azurerm_subnet.subnet[each.key].id
}