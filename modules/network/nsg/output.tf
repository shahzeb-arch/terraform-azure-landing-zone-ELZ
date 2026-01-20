output "network_security_group_id" {
    description = "Map of network security group IDs"
  value    = azurerm_network_security_group.this[each.key].id
}