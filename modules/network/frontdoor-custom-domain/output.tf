output "frontdoor_profile_id" {
  value = azurerm_cdn_frontdoor_profile.this.id
}

output "frontdoor_endpoint_host_name" {
  value = azurerm_cdn_frontdoor_endpoint.this.host_name
}

output "frontdoor_custom_domain_validation_token" {
  value = try(azurerm_cdn_frontdoor_custom_domain.this[0].validation_token, null)
}
