output "vnet_id" {
    value = {
        for k, v in azurerm_virtual_network.vnet : k => v.id
    }
    }
output "vnet_address_space" {
  description = "The address space of the newly created vNet"
  value       = {for k, v in azurerm_virtual_network.vnet : k => v.address_space}
}