data "azurerm_resource_group" "rg" {
  for_each = var.vnets
  name     = each.value.resource_group_name
  # location = each.value.location
}

resource "azurerm_virtual_network" "vnet" {
  for_each = var.vnets

  name                = each.value.name
  location            = coalesce(each.value.location, data.azurerm_resource_group.rg[each.key].location)
  resource_group_name = data.azurerm_resource_group.rg[each.key].name
  address_space       = each.value.address_space

  bgp_community           = each.value.bgp_community
  edge_zone               = each.value.edge_zone
  flow_timeout_in_minutes = each.value.flow_timeout_in_minutes
  dns_servers             = each.value.dns_servers
  tags                    = each.value.tags

  # ---- OPTIONAL DDOS (ATTACH ONLY) ----
  dynamic "ddos_protection_plan" {
    for_each = (
      each.value.ddos_protection_plan != null &&
      each.value.ddos_protection_plan.enable == true &&
      each.value.ddos_protection_plan.id != null
    ) ? [1] : []

    content {
      enable = true
      id     = each.value.ddos_protection_plan.id
    }
  }

  # ---- OPTIONAL ENCRYPTION ----
  dynamic "encryption" {
    for_each = each.value.encryption != null ? [each.value.encryption] : []

    content {
      enforcement = encryption.value.enforcement
    }
  }

  lifecycle {
    ignore_changes = [tags]
  }
}
