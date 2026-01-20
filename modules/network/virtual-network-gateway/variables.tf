variable "config" {
  type = map(object({
    name                                = string
    location                            = string
    virtual_network_name                = string
    virtual_network_resource_group_name = string

    subnet_id = optional(string)

    type       = string # Vpn / ExpressRoute
    vpn_type   = optional(string)
    sku        = string
    generation = optional(string)

    enable_bgp    = optional(bool)
    active_active = optional(bool)

    public_ips = map(object({
      name                = string
      resource_group_name = string
    }))

    bgp = optional(object({
      asn         = number
      peer_weight = number
    }))

    p2s = optional(object({
      address_space        = list(string)
      vpn_client_protocols = list(string)
      vpn_auth_types       = list(string)

      aad_tenant   = optional(string)
      aad_audience = optional(string)
      aad_issuer   = optional(string)
    }))

    s2s = optional(object({
      name             = string
      gateway_address  = string
      address_space    = list(string)
      shared_key       = string
      connection_name  = string
    }))

    expressroute = optional(object({
      circuit_id     = string
      connection_name = string
    }))

    tags = optional(map(string))
  }))
}
