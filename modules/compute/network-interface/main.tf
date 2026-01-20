resource "azurerm_network_interface" "nic" {
  for_each = var.config
  name                          = each.value.name
  resource_group_name           = data.azurerm_resource_group.rg.name
  location                      = each.value.location
  dns_servers                   = each.value.dns_servers
  ip_forwarding_enabled         = each.value.ip_forwarding_enabled
  accelerated_networking_enabled = each.value.accelerated_networking_enabled
  internal_dns_name_label       = each.value.internal_dns_name_label
  tags                          = each.value.tags
  ip_configuration {
    name                          = lower("ipconig-${format("vm%s%s", lower(replace(each.value.virtual_machine_name, "/[[:^alnum:]]/", "")), count.index + 1)}")
    primary                       = true
    subnet_id                     = data.azurerm_subnet.snet.id
    private_ip_address_allocation = each.value.private_ip_address_allocation_type
    private_ip_address            = each.value.private_ip_address_allocation_type == "Static" ? element(concat(each.value.private_ip_address, [""]), count.index) : null
    public_ip_address_id          = each.value.enable_public_ip_address == true ? element(concat(dataazurerm_public_ip.pip.*.id, [""]), count.index) : null
  }

  lifecycle {
    ignore_changes = [
      tags,
    ]
  }
}