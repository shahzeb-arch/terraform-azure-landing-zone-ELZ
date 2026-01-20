variable "config" {
  
type  = map(object({
    name                = string
    location            = string
    resource_group_name = string

    bgp_route_propagation_enabled = optional(bool, false)

    tags  = optional(map(string))
    routes = map(object({
      name                   = string
      address_prefix         = string
      next_hop_type          = string
      next_hop_in_ip_address = optional(string)
    }))
  })    
)
}