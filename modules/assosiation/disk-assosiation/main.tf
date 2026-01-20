data "azurerm_managed_disk" "disk" {
  for_each = var.config

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  
}
data "azurerm_virtual_machine" "vm" {
  for_each = var.config
  
    name                = each.value.virtual_machine_name
    resource_group_name = each.value.resource_group_name
}


resource "azurerm_virtual_machine_data_disk_attachment" "main" {
  for_each = var.config

  managed_disk_id    = azurerm_managed_disk.main[each.key].id
  virtual_machine_id = azurerm_linux_virtual_machine.main.id

  lun     = each.value.lun
  caching = each.value.caching
}