resource "azurerm_firewall" "this" {
  for_each = var.config

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location

  sku_name = each.value.sku_name
  sku_tier = each.value.sku_tier

  firewall_policy_id = each.value.firewall_policy_id

  dynamic "ip_configuration" {
    for_each = each.value.ip_configurations
    content {
      name                 = ip_configuration.value.name
      subnet_id            = ip_configuration.value.subnet_id
      public_ip_address_id = ip_configuration.value.public_ip_id
    }
  }

  dynamic "management_ip_configuration" {
    for_each = each.value.management_ip_configuration != null ? [each.value.management_ip_configuration] : []
    content {
      name                 = management_ip_configuration.value.name
      subnet_id            = management_ip_configuration.value.subnet_id
      public_ip_address_id = management_ip_configuration.value.public_ip_id
    }
  }
  dynamic "virtual_hub" {
    for_each = each.value.virtual_hub != null ? [each.value.virtual_hub] : []
    content {
      virtual_hub_id  = virtual_hub.value.virtual_hub_id
      public_ip_count = coalesce(virtual_hub.value.public_ip_count, 1)
    }
  }

  tags = each.value.tags
}
