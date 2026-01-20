variable "config" {
  type = map(object({
    name                                = string
    location                            = string
    resource_group_name                 = string
    subnet_name                         = string
    subnet_virtual_network_name         = string
    subnet_resource_group_name          = string
    dns_servers                         = optional(list(string))
    ip_forwarding_enabled               = optional(bool)
    accelerated_networking_enabled      = optional(bool)
    internal_dns_name_label             = optional(string)
    tags                                = optional(map(string))
    private_ip_address_allocation_type  = string
    enable_public_ip_address            = optional(bool)
  }))


  default = {
    "name" = {
      name                                = "devtest-nic1"
      location                            = "Central India"
      resource_group_name                 = "dev-rg-001"
      subnet_name                         = "dev-subnet-001"
      subnet_virtual_network_name         = "dev-vnet-001"
      subnet_resource_group_name          = "dev-rg-001"
      dns_servers                         = []
      ip_forwarding_enabled               = false
      accelerated_networking_enabled      = false
      internal_dns_name_label             = null
      tags                                = {}
    }
  }
}