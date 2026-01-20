variable "config" {
  description = "Configuration for public IP addresses"
  type = map(object({
    name                                 = string
    resource_group_name                  = string
    location                             = optional(string)
    allocation_method                    = string
    sku                                  = optional(string, "Standard")
    sku_tier                             = optional(string, "Regional")
    zones                                = optional(list(string))
    edge_zone                           = optional(string)
    ip_version                          = optional(string, "IPv4")
    idle_timeout_in_minutes              = optional(number, 4)
    ip_tags                             = optional(map(string))
    domain_name_label                   = optional(string)
    domain_name_label_scope             = optional(string)
    reverse_fqdn                         = optional(string)
    public_ip_prefix_id                 = optional(string)
    ddos_protection_mode                = optional(string, "VirtualNetworkInherited")
    ddos_protection_plan_id             = optional(string)
    tags                                = optional(map(string))
  }))
}