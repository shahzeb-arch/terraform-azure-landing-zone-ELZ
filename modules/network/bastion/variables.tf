variable "bastions" {
  description = "Azure Bastion configurations"
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    vnet_id             = string
    subnet_id           = string # AzureBastionSubnet
    sku                 = optional(string, "Standard")
    scale_units         = optional(number, 2)
    copy_paste_enabled  = optional(bool, true)
    file_copy_enabled   = optional(bool, true)
    ip_connect_enabled  = optional(bool, true)
    tunneling_enabled   = optional(bool, true)
    shareable_link_enabled = optional(bool, false)
    tags                = map(string)
  }))
}
