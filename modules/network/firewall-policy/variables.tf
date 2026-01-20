variable "config" {
  type = map(object({
    name                = string
    resource_group_name = string
    location            = optional(string)
    sku                 = optional(string)
    base_policy_id      = optional(string)

    threat_intelligence_mode = optional(string)

    dns = optional(object({
      servers       = optional(list(string))
      proxy_enabled = optional(bool)
    }))

    application_rules = optional(map(object({
      priority = number
      action   = string
      rules = map(object({
        name             = string
        description      = optional(string)
        source_addresses = optional(list(string))
        source_ip_groups = optional(list(string))
        fqdn_tags        = optional(list(string))
        target_fqdns     = optional(list(string))
        protocol = object({
          type = string
          port = number
        })
      }))
    })))

    network_rules = optional(map(object({
      priority = number
      action   = string
      rules = map(object({
        name                  = string
        description           = optional(string)
        source_addresses      = optional(list(string))
        destination_addresses = optional(list(string))
        destination_ports     = list(string)
        protocols             = list(string)
      }))
    })))

    nat_rules = optional(map(object({
      priority = number
      action   = string
      rules = map(object({
        name                  = string
        description           = optional(string)
        source_addresses      = optional(list(string))
        destination_addresses = optional(list(string))
        destination_ports     = list(string)
        protocols             = list(string)
        translated_address    = string
        translated_port       = string
      }))
    })))

    tags = optional(map(string))
  }))
}
