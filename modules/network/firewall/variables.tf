variable "config" {
  description = "Configuration for Azure Firewall"
  type = map(object({
    name                = string
    resource_group_name = string
    location            = optional(string)
    sku_name            = optional(string)
    sku_tier            = optional(string)
    firewall_policy_id  = optional(string)
    ip_configurations   = list(object({
      name                 = string
      subnet_id            = string
      public_ip_address_id = string
    }))
    management_ip_configuration = optional(object({
      name                 = string
      subnet_id            = string
      public_ip_address_id = string
    }))
    virtual_hub   = optional(object({
      virtual_hub_id  = string
      public_ip_count = number
    }))
    tags          = optional(map(string))
  }))
}