output "firewall_id" {
  description = "Map of firewall IDs"
  value = {
    for key, fw in azurerm_firewall.this : key => fw.id
  }
}