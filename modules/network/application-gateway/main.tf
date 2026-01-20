data "azurerm_resource_group" "rg" {
  for_each = var.config
  name     = each.value.resource_group_name
}

data "azurerm_subnet" "subnet" {
  for_each = var.config
  name                 = each.value.subnet.name
  virtual_network_name = each.value.subnet.virtual_network_name
  resource_group_name  = each.value.subnet.resource_group_name
}

resource "azurerm_public_ip" "pip" {
  for_each = var.config

  name                = each.value.public_ip.name
  resource_group_name = each.value.resource_group_name
  location            = coalesce(each.value.location, data.azurerm_resource_group.rg[each.key].location)
  allocation_method   = coalesce(each.value.public_ip.allocation_method, "Static")
  sku                 = coalesce(each.value.public_ip.sku, "Standard")
  domain_name_label   = each.value.public_ip.domain_name_label
}

resource "azurerm_application_gateway" "appgw" {
  for_each = var.config

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = coalesce(each.value.location, data.azurerm_resource_group.rg[each.key].location)
  enable_http2        = coalesce(each.value.enable_http2, true)
  zones               = each.value.zones
  firewall_policy_id  = each.value.firewall_policy_id

  sku {
    name     = each.value.sku.name
    tier     = each.value.sku.tier
    capacity = each.value.autoscale == null ? each.value.sku.capacity : null
  }

  dynamic "autoscale_configuration" {
    for_each = each.value.autoscale != null ? [each.value.autoscale] : []
    content {
      min_capacity = autoscale_configuration.value.min_capacity
      max_capacity = autoscale_configuration.value.max_capacity
    }
  }

  gateway_ip_configuration {
    name      = "gw-ipc"
    subnet_id = data.azurerm_subnet.subnet[each.key].id
  }

  frontend_ip_configuration {
    name                 = "fe-ip"
    public_ip_address_id = azurerm_public_ip.this[each.key].id
  }

  dynamic "frontend_port" {
    for_each = each.value.frontend_ports
    content {
      name = frontend_port.key
      port = frontend_port.value.port
    }
  }

  dynamic "backend_address_pool" {
    for_each = each.value.backend_address_pools
    content {
      name         = backend_address_pool.value.name
      ip_addresses = backend_address_pool.value.ip_addresses
      fqdns        = backend_address_pool.value.fqdns
    }
  }

  dynamic "backend_http_settings" {
    for_each = each.value.backend_http_settings
    content {
      name                  = backend_http_settings.value.name
      port                  = backend_http_settings.value.port
      protocol              = backend_http_settings.value.protocol
      cookie_based_affinity = lookup(backend_http_settings.value, "cookie_based_affinity", "Disabled")
      request_timeout       = lookup(backend_http_settings.value, "request_timeout", 30)
    }
  }

  dynamic "http_listener" {
    for_each = each.value.http_listeners
    content {
      name                           = http_listener.value.name
      frontend_ip_configuration_name = "fe-ip"
      frontend_port_name             = http_listener.value.frontend_port_name
      protocol                       = http_listener.value.protocol
    }
  }

  dynamic "request_routing_rule" {
    for_each = each.value.request_routing_rules
    content {
      name                       = request_routing_rule.value.name
      rule_type                  = request_routing_rule.value.rule_type
      http_listener_name         = request_routing_rule.value.http_listener_name
      backend_address_pool_name  = request_routing_rule.value.backend_address_pool_name
      backend_http_settings_name = request_routing_rule.value.backend_http_settings_name
    }
  }

  dynamic "waf_configuration" {
  for_each = each.value.waf_configuration != null ? [each.value.waf_configuration] : []

  content {
    enabled                  = true
    firewall_mode            = lookup(waf_configuration.value, "firewall_mode", "Detection")
    rule_set_type            = "OWASP"
    rule_set_version         = lookup(waf_configuration.value, "rule_set_version", "3.1")
    file_upload_limit_mb     = lookup(waf_configuration.value, "file_upload_limit_mb", 100)
    max_request_body_size_kb = lookup(waf_configuration.value, "max_request_body_size_kb", 128)

    dynamic "disabled_rule_group" {
      for_each = lookup(waf_configuration.value, "disabled_rule_group", [])
      content {
        rule_group_name = disabled_rule_group.value.rule_group_name
        rules           = disabled_rule_group.value.rules
      }
    }

    dynamic "exclusion" {
      for_each = lookup(waf_configuration.value, "exclusion", [])
      content {
        match_variable          = exclusion.value.match_variable
        selector                = exclusion.value.selector
        selector_match_operator = exclusion.value.selector_match_operator
      }
    }
  }
}


  tags = each.value.tags
}
