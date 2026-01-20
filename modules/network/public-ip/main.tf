data "azurerm_resource_group" "rg" {
  for_each = var.config
  name     = each.value.resource_group_name
}

resource "azurerm_public_ip" "public_ip" {
  for_each = var.config

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = coalesce(each.value.location, data.azurerm_resource_group.rg[each.key].location)

  allocation_method = each.value.allocation_method
  sku               = coalesce(each.value.sku, "Standard")
  sku_tier          = coalesce(each.value.sku_tier, "Regional")

  zones                    = each.value.zones
  edge_zone               = each.value.edge_zone
  ip_version              = each.value.ip_version
  idle_timeout_in_minutes = each.value.idle_timeout_in_minutes
  ip_tags                 = each.value.ip_tags

  domain_name_label       = each.value.domain_name_label
  domain_name_label_scope = each.value.domain_name_label_scope
  reverse_fqdn            = each.value.reverse_fqdn

  public_ip_prefix_id = each.value.public_ip_prefix_id

  # ---- OPTIONAL DDOS (ATTACH ONLY) ----
  ddos_protection_mode    = coalesce(each.value.ddos_protection_mode, "VirtualNetworkInherited")
  ddos_protection_plan_id = (
    each.value.ddos_protection_mode == "Enabled"
    ? each.value.ddos_protection_plan_id
    : null
  )

  tags = merge(
    {
      Environment = "dev"
      Owner       = "Shahzeb"
      ManagedBy   = "Terraform"
      Component   = "Network"
    },
    each.value.tags
  )

  lifecycle {
    ignore_changes = [tags]
  }
}
