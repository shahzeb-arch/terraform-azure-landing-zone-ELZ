variable "config" {
  description = "Configuration for network security groups"
  type = map(object({
    name                = string
    resource_group_name = string
    location            = optional(string)
    rules               = list(object({
      name                       = string
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      source_port_range          = optional(string)
      destination_port_range     = optional(string)
      source_address_prefix      = optional(string)
      destination_address_prefix = optional(string)
      description                = optional(string)
    }))
    tags                = optional(map(string))
  }))
}