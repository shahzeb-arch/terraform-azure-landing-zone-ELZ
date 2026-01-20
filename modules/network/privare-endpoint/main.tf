# ---- RESOURCE GROUP LOOKUP ----
data "azurerm_resource_group" "rg" {
  for_each = var.config
  name     = each.value.resource_group_name
}

# ---- SUBNET LOOKUP (NO HARDCODED ID) ----
data "azurerm_subnet" "subnet" {
  for_each = var.config

  name                 = each.value.subnet.name
  virtual_network_name = each.value.subnet.virtual_network_name
  resource_group_name  = each.value.subnet.resource_group_name
}

# ---- PRIVATE ENDPOINT ----
resource "azurerm_private_endpoint" "this" {
  for_each = var.config

  name                = each.value.name
  location            = coalesce(each.value.location, data.azurerm_resource_group.rg[each.key].location)
  resource_group_name = each.value.resource_group_name
  subnet_id           = data.azurerm_subnet.subnet[each.key].id

  custom_network_interface_name = each.value.custom_network_interface_name

  # ---- PRIVATE SERVICE CONNECTION ----
  private_service_connection {
    name                           = each.value.private_service_connection.name
    is_manual_connection           = each.value.private_service_connection.is_manual_connection
    private_connection_resource_id = each.value.private_service_connection.resource_id
    subresource_names              = each.value.private_service_connection.subresource_names
    request_message                = each.value.private_service_connection.request_message
  }

  # ---- OPTIONAL STATIC IP ----
  dynamic "ip_configuration" {
    for_each = each.value.ip_configuration != null ? [each.value.ip_configuration] : []

    content {
      name               = ip_configuration.value.name
      private_ip_address = ip_configuration.value.private_ip_address
      subresource_name   = ip_configuration.value.subresource_name
      member_name        = ip_configuration.value.member_name
    }
  }

  # ---- OPTIONAL PRIVATE DNS ZONE GROUP ----
  dynamic "private_dns_zone_group" {
    for_each = each.value.private_dns_zone_group != null ? [each.value.private_dns_zone_group] : []

    content {
      name                 = private_dns_zone_group.value.name
      private_dns_zone_ids = private_dns_zone_group.value.private_dns_zone_ids
    }
  }

  tags = merge(
    {
      Environment = "dev"
      Owner       = "Shahzeb"
      ManagedBy   = "Terraform"
      Component   = "Network"
    },
    each.value.tags
  )
}
