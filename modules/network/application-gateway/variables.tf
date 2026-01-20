variable "config" {
  type = map(object({
    name                = string
    resource_group_name = string
    location            = optional(string)

    enable_http2       = optional(bool)
    zones              = optional(list(string))
    firewall_policy_id = optional(string)

    sku = object({
      name     = string
      tier     = string
      capacity = optional(number)
    })

    autoscale = optional(object({
      min_capacity = number
      max_capacity = number
    }))

    subnet = object({
      name                 = string
      virtual_network_name = string
      resource_group_name  = string
    })

    public_ip = object({
      name              = string
      allocation_method = optional(string)
      sku               = optional(string)
      domain_name_label = optional(string)
    })

    frontend_ports = map(object({
      port = number
    }))

    backend_address_pools = map(object({
      name         = string
      ip_addresses = optional(list(string))
      fqdns        = optional(list(string))
    }))

    backend_http_settings = map(object({
      name                  = string
      port                  = number
      protocol              = string
      cookie_based_affinity = optional(string)
      request_timeout       = optional(number)
    }))

    http_listeners = map(object({
      name               = string
      frontend_port_name = string
      protocol           = string
    }))

    request_routing_rules = map(object({
      name                       = string
      rule_type                  = string
      http_listener_name         = string
      backend_address_pool_name  = string
      backend_http_settings_name = string
    }))

    # 🔐 OPTIONAL WAF (INLINE)
    waf_configuration = optional(object({
      firewall_mode            = optional(string)
      rule_set_version         = optional(string)
      file_upload_limit_mb     = optional(number)
      max_request_body_size_kb = optional(number)

      disabled_rule_group = optional(list(object({
        rule_group_name = string
        rules           = list(string)
      })))

      exclusion = optional(list(object({
        match_variable          = string
        selector                = string
        selector_match_operator = string
      })))
    }))

    tags = optional(map(string))
  }))
}
