variable "config" {
  type = map(object({
    subnet_name                                = string
    resource_group_name                 = string
    virtual_network_name                = string
    virtual_network_resource_group_name = string
    address_prefixes                    = list(string)
    default_outbound_access_enabled     = optional(bool)
    private_endpoint_network_policies   = optional(string)
    private_link_service_network_policies_enabled = optional(bool)
    service_endpoint_policy_ids         = optional(list(string))
    service_endpoints                   = optional(list(string))
    delegations                         = optional(list(object({
      name                = string
      service_delegation  = object({
        name    = string
        actions = list(string)
      })
    })))
  }))
}