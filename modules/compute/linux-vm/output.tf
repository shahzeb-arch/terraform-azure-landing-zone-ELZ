output "name" {
  value = azurerm_linux_virtual_machine.linux_vm.name
}
output "id" {
  value = azurerm_linux_virtual_machine.linux_vm.id
}
output "private_ip_addresses" {
  value = {
    for k, nic in data.azurerm_network_interface.nic :
    k => nic.private_ip_address if nic.vm_key == k
  }
}