resource "azurerm_route_table" "rt" {
  for_each = var.config

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  bgp_route_propagation_enabled = each.value.bgp_route_propagation_enabled

  tags = merge(
    {
      Environment = "dev"
      Owner       = "Shahzeb"
      ManagedBy   = "Terraform"
      Project     = "Enterprise-Landing-Zone"
    },
    each.value.tags
  )
}

resource "azurerm_route" "route" {
  for_each = merge([
    for rt_key, rt in var.config : {
      for route_key, route in rt.routes :
      "${rt_key}.${route_key}" => {
        route_table_name    = rt.name
        resource_group_name = rt.resource_group_name
        route               = route
  
    }
  }
  ]...) 
  name                   = each.value.route.name
  address_prefix         = each.value.route.address_prefix
  next_hop_type          = each.value.route.next_hop_type
  next_hop_in_ip_address = each.value.route.next_hop_in_ip_address

  resource_group_name = each.value.resource_group_name
  route_table_name    = each.value.route_table_name
}
