output "firewall_policy_ids" {
  description = "Map of Azure Firewall Policy IDs"
  value = {
    for k, v in azurerm_firewall_policy.this : k => v.id
  }
}
