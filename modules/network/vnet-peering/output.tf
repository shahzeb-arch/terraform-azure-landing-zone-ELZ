output "vnet_peering_ids" {
  description = "Map of virtual network peering IDs"
  value = {
    for k, v in azurerm_virtual_network_peering.this : k => v.id
  }
}
