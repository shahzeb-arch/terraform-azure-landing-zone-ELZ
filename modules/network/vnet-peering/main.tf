# ---- REMOTE VNET LOOKUP ----
data "azurerm_virtual_network" "remote" {
  for_each = {
    for k, v in var.config : k => v
    if v.remote_virtual_network != null
  }

  name                = each.value.remote_virtual_network.name
  resource_group_name = each.value.remote_virtual_network.resource_group_name
}

# ---- VNET PEERING ----
resource "azurerm_virtual_network_peering" "this" {
  for_each = var.config

  name                 = each.value.name
  resource_group_name  = each.value.resource_group_name
  virtual_network_name = each.value.virtual_network_name

  remote_virtual_network_id = data.azurerm_virtual_network.remote[each.key].id

  allow_virtual_network_access = coalesce(each.value.allow_virtual_network_access, true)
  allow_forwarded_traffic      = coalesce(each.value.allow_forwarded_traffic, false)
  allow_gateway_transit        = coalesce(each.value.allow_gateway_transit, false)
  use_remote_gateways          = coalesce(each.value.use_remote_gateways, false)

  local_subnet_names  = each.value.local_subnet_names
  remote_subnet_names = each.value.remote_subnet_names

  peer_complete_virtual_networks_enabled = coalesce(
    each.value.peer_complete_virtual_networks_enabled,
    true
  )

  only_ipv6_peering_enabled = each.value.only_ipv6_peering_enabled
  triggers                  = each.value.triggers
}
