data "azurerm_firewall" "fw" {
  for_each = var.config

  name                = each.value.firewall_name
  resource_group_name = each.value.firewall_rg_name
}

resource "azurerm_firewall" "association" {
  for_each = var.config

  name                = data.azurerm_firewall.fw[each.key].name
  location            = data.azurerm_firewall.fw[each.key].location
  resource_group_name = data.azurerm_firewall.fw[each.key].resource_group_name

  sku_name = data.azurerm_firewall.fw[each.key].sku_name
  sku_tier = data.azurerm_firewall.fw[each.key].sku_tier

  firewall_policy_id = each.value.firewall_policy_id

  # retain existing config
  # ip_configuration            = data.azurerm_firewall.fw[each.key].ip_configuration
  # management_ip_configuration = data.azurerm_firewall.fw[each.key].management_ip_configuration
  zones                       = data.azurerm_firewall.fw[each.key].zones
  threat_intel_mode           = data.azurerm_firewall.fw[each.key].threat_intel_mode
  dns_servers                 = data.azurerm_firewall.fw[each.key].dns_servers
  private_ip_ranges           = data.azurerm_firewall.fw[each.key].private_ip_ranges
  # virtual_hub                 = data.azurerm_firewall.fw[each.key].virtual_hub
  tags                        = data.azurerm_firewall.fw[each.key].tags
}
