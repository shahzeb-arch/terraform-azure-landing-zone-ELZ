output "route_table_id" {
  value = { for key, rt in azurerm_route_table.rt : key => rt.id }
}