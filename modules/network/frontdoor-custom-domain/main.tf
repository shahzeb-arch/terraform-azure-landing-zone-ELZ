############################
# Resource Group (DATA)
############################
data "azurerm_resource_group" "rg" {
  name = var.resource_group_name
}

############################
# Front Door Profile
# Root container for Front Door
############################
resource "azurerm_cdn_frontdoor_profile" "this" {
  name                = var.profile_name
  resource_group_name = data.azurerm_resource_group.rg.name
  sku_name            = var.sku_name

  tags = var.tags
}

############################
# Front Door Endpoint
# Public AzureFD hostname
############################
resource "azurerm_cdn_frontdoor_endpoint" "this" {
  name                     = var.endpoint_name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
  enabled                  = true
}

############################
# Origin Group
# Logical backend group
############################
resource "azurerm_cdn_frontdoor_origin_group" "this" {
  name                     = var.origin_group_name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  load_balancing {
    successful_samples_required = 3
  }

  health_probe {
    interval_in_seconds = 30
    path                = "/"
    protocol            = "Https"
    request_type        = "GET"
  }
}

############################
# Origin (App Gateway)
# Backend target
############################
############################
# Origin (App Gateway)
############################
resource "azurerm_cdn_frontdoor_origin" "this" {
  for_each = var.frontdoor.backends

  name                          = each.key
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.this.id

  host_name          = each.value.host_name
  origin_host_header = each.value.host_name
  http_port          = 80
  https_port         = 443
  priority           = each.value.priority
  weight             = each.value.weight
  enabled            = true



  # REQUIRED for HTTPS backends
  certificate_name_check_enabled = true
}


############################
# Route
# Traffic rules (/* → backend)
############################
############################
# Route
############################
resource "azurerm_cdn_frontdoor_route" "this" {
  name                      = var.route_name
  cdn_frontdoor_endpoint_id = azurerm_cdn_frontdoor_endpoint.this.id

  # ✅ REQUIRED
  cdn_frontdoor_origin_ids = [
    azurerm_cdn_frontdoor_origin.this.id
  ]

  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.this.id

  patterns_to_match   = ["/*"]
  supported_protocols = ["Http", "Https"]

  forwarding_protocol    = "HttpsOnly"
  https_redirect_enabled = true
  link_to_default_domain = true
}


############################
# Custom Domain (Optional)
############################
resource "azurerm_cdn_frontdoor_custom_domain" "this" {
  count = var.custom_domain != null ? 1 : 0

  name                     = var.custom_domain.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
  host_name                = var.custom_domain.host_name
  dns_zone_id              = var.custom_domain.dns_zone_id

  tls {
    certificate_type    = "ManagedCertificate"
    minimum_tls_version = "TLS12"
  }
}
