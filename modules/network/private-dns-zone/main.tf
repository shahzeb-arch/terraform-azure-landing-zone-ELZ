# 1️⃣ Private DNS Zone
resource "azurerm_private_dns_zone" "this" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = var.rg_name
}

# 2️⃣ Link DNS to VNet
resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  name                  = "vnet-link"
  resource_group_name   = var.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.this.name
  virtual_network_id   = var.vnet_id
}
