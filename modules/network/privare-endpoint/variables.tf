variable "config" {
  description = "Configuration for private endpoints"
  type = map(object({
    name                                = string
    resource_group_name                 = string
    location                            = optional(string)
    subnet                              = object({
      name                 = string
      virtual_network_name = string
      resource_group_name  = string
    })
    custom_network_interface_name       = optional(string)
    private_service_connection          = object({
      name                           = string
      is_manual_connection           = bool
      resource_id                    = string
      subresource_names              = list(string)
      request_message                = optional(string)
    })
    ip_configuration                    = optional(object({
      name               = string
      private_ip_address = string
      subresource_name   = string
      member_name        = string
    }))
    private_dns_zone_group              = optional(object({
      name                 = string
      private_dns_zone_ids = list(string)
    }))
    tags                                = optional(map(string))
  }))
}