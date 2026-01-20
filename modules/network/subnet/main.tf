data "azurerm_virtual_network" "name" {
    for_each = var.config
  name                = each.value.virtual_network_name
  resource_group_name = each.value.virtual_network_resource_group_name
}
resource "azurerm_subnet" "this" {
  for_each = var.config

  name                 = each.value.subnet_name
  resource_group_name  = each.value.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.name[each.key].name
  address_prefixes     = each.value.address_prefixes

  default_outbound_access_enabled               = each.value.default_outbound_access_enabled
  private_endpoint_network_policies             = each.value.private_endpoint_network_policies
  private_link_service_network_policies_enabled = each.value.private_link_service_network_policies_enabled
  service_endpoint_policy_ids                   = each.value.service_endpoint_policy_ids
  service_endpoints                             = each.value.service_endpoints

  dynamic "delegation" {
    for_each = each.value.delegations != null ? each.value.delegations : []

    content {
      name = delegation.value.name

      service_delegation {
        name    = delegation.value.service_delegation.name
        actions = delegation.value.service_delegation.actions
      }
    }
  }
}
