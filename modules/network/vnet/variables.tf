variable "vnets" {
  type = map(object({
    name                = string
    resource_group_name = string
    address_space       = list(string)

    location = optional(string)

    bgp_community           = optional(string)
    edge_zone               = optional(string)
    flow_timeout_in_minutes = optional(number)
    dns_servers             = optional(list(string))
    tags                    = optional(map(string))

    ddos_protection_plan = optional(object({
      enable = bool
      id     = string
    }))

    encryption = optional(object({
      enforcement = string
    }))
  }))
}