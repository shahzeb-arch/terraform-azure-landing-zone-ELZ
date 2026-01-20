variable "config" {
  description = "Configuration for virtual network peerings"
  type = map(object({
    name                                 = string
    resource_group_name                  = string
    virtual_network_name                 = string
    remote_virtual_network               = object({
      name                = string
      resource_group_name = string
    })
    allow_virtual_network_access         = optional(bool, true)
    allow_forwarded_traffic              = optional(bool, false)
    allow_gateway_transit                = optional(bool, false)
    use_remote_gateways                  = optional(bool, false)
    local_subnet_names                   = optional(list(string))
    remote_subnet_names                  = optional(list(string))
    peer_complete_virtual_networks_enabled = optional(bool, true)
    only_ipv6_peering_enabled            = optional(bool, false)
    triggers                             = optional(map(string))
  }))
}