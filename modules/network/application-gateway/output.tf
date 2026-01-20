output "application_gateway_ids" {
  description = "Map of Application Gateway IDs"
  value = {
    for k, v in azurerm_application_gateway.appgw : k => v.id
  }
}

output "frontend_public_ip_ids" {
  description = "Map of Public IP IDs for Application Gateways"
  value = {
    for k, v in azurerm_public_ip.appgw : k => v.id
  }
}
