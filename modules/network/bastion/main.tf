#########################################
# Public IP for Bastion
#########################################
resource "azurerm_public_ip" "this" {
  for_each = var.bastions

  name                = "pip-${each.value.name}"
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = each.value.tags
}

#########################################
# Azure Bastion Host
#########################################
resource "azurerm_bastion_host" "this" {
  for_each = var.bastions

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  sku                 = each.value.sku
  scale_units         = each.value.scale_units

  copy_paste_enabled      = each.value.copy_paste_enabled
  file_copy_enabled      = each.value.file_copy_enabled
  ip_connect_enabled     = each.value.ip_connect_enabled
  tunneling_enabled      = each.value.tunneling_enabled
  shareable_link_enabled = each.value.shareable_link_enabled

  ip_configuration {
    name                 = "bastion-ipcfg"
    subnet_id            = each.value.subnet_id
    public_ip_address_id = azurerm_public_ip.this[each.key].id
  }

  tags = each.value.tags
}
