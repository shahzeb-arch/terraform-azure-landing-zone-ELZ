data "azurerm_subnet" "gateway" {
  for_each = {
    for k, v in var.config : k => v
    if v.subnet_id == null
  }

  name                 = "GatewaySubnet"
  virtual_network_name = each.value.virtual_network_name
  resource_group_name  = each.value.virtual_network_resource_group_name
}
data "azurerm_public_ip" "gateway" {
  for_each = {
    for gw_key, gw in var.config :
    gw_key => gw.public_ips
  }

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
}
resource "azurerm_virtual_network_gateway" "this" {
  for_each = var.config

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.virtual_network_resource_group_name

  type       = each.value.type            # Vpn / ExpressRoute
  vpn_type   = each.value.vpn_type        # RouteBased / PolicyBased
  sku        = each.value.sku
  generation = each.value.generation

  enable_bgp    = lookup(each.value, "enable_bgp", false)
  active_active = lookup(each.value, "active_active", false)

  tags = each.value.tags

  # -------------------------
  # IP CONFIGURATION (MANDATORY)
  # -------------------------
  dynamic "ip_configuration" {
    for_each = each.value.public_ips

    content {
      name                          = ip_configuration.key
      public_ip_address_id          = data.azurerm_public_ip.gateway[each.key].id
      subnet_id                     = each.value.subnet_id != null ? each.value.subnet_id : data.azurerm_subnet.gateway[each.key].id
      private_ip_address_allocation = "Dynamic"
    }
  }

  # -------------------------
  # BGP (OPTIONAL)
  # -------------------------
  dynamic "bgp_settings" {
    for_each = each.value.bgp != null ? [each.value.bgp] : []

    content {
      asn         = bgp_settings.value.asn
      peer_weight = bgp_settings.value.peer_weight
    }
  }

  # -------------------------
  # POINT TO SITE (OPTIONAL)
  # -------------------------
  dynamic "vpn_client_configuration" {
    for_each = each.value.p2s != null ? [each.value.p2s] : []

    content {
      address_space        = vpn_client_configuration.value.address_space
      vpn_client_protocols = vpn_client_configuration.value.vpn_client_protocols
      vpn_auth_types       = vpn_client_configuration.value.vpn_auth_types

      aad_tenant   = lookup(vpn_client_configuration.value, "aad_tenant", null)
      aad_audience = lookup(vpn_client_configuration.value, "aad_audience", null)
      aad_issuer   = lookup(vpn_client_configuration.value, "aad_issuer", null)
    }
  }
}
resource "azurerm_local_network_gateway" "s2s" {
  for_each = {
    for k, v in var.config :
    k => v.s2s
    if v.s2s != null
  }

  name                = each.value.name
  location            = var.config[each.key].location
  resource_group_name = var.config[each.key].virtual_network_resource_group_name
  gateway_address     = each.value.gateway_address
  address_space       = each.value.address_space
}
resource "azurerm_virtual_network_gateway_connection" "s2s" {
  for_each = {
    for k, v in var.config :
    k => v.s2s
    if v.s2s != null
  }

  name                       = each.value.connection_name
  location                   = var.config[each.key].location
  resource_group_name        = var.config[each.key].virtual_network_resource_group_name
  type                       = "IPsec"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.this[each.key].id
  local_network_gateway_id   = azurerm_local_network_gateway.s2s[each.key].id
  shared_key                = each.value.shared_key
}
resource "azurerm_virtual_network_gateway_connection" "expressroute" {
  for_each = {
    for k, v in var.config :
    k => v.expressroute
    if v.expressroute != null
  }

  name                       = each.value.connection_name
  location                   = var.config[each.key].location
  resource_group_name        = var.config[each.key].virtual_network_resource_group_name
  type                       = "ExpressRoute"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.this[each.key].id
  express_route_circuit_id   = each.value.circuit_id
}
