data "azurerm_resource_group" "rg" {
  for_each = var.config
  name     = each.value.resource_group_name
}

resource "azurerm_firewall_policy" "this" {
  for_each = var.config

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = coalesce(each.value.location, data.azurerm_resource_group.rg[each.key].location)
  sku                 = coalesce(each.value.sku, "Standard")
  base_policy_id      = each.value.base_policy_id

  threat_intelligence_mode = coalesce(each.value.threat_intelligence_mode, "Alert")

  dynamic "dns" {
    for_each = each.value.dns != null ? [each.value.dns] : []
    content {
      servers       = dns.value.servers
      proxy_enabled = dns.value.proxy_enabled
    }
  }

  tags = merge(
    {
      Environment = "dev"
      Owner       = "Shahzeb"
      ManagedBy   = "Terraform"
      Component   = "Network-Security"
    },
    each.value.tags
  )
}

# ---------------- APPLICATION RULE COLLECTIONS ----------------
resource "azurerm_firewall_policy_application_rule_collection" "this" {
  for_each = merge([
    for pk, p in var.config : {
      for ck, c in coalesce(p.application_rules, {}) :
      "${pk}.${ck}" => {
        policy_key = pk
        policy_id  = azurerm_firewall_policy.this[pk].id
        collection = c
      }
    }
  ]...)

  name               = each.key
  firewall_policy_id = each.value.policy_id
  priority           = each.value.collection.priority
  action             = each.value.collection.action

  dynamic "rule" {
    for_each = each.value.collection.rules
    content {
      name             = rule.value.name
      description      = rule.value.description
      source_addresses = rule.value.source_addresses
      source_ip_groups = rule.value.source_ip_groups
      fqdn_tags        = rule.value.fqdn_tags
      target_fqdns     = rule.value.target_fqdns

      protocol {
        type = rule.value.protocol.type
        port = rule.value.protocol.port
      }
    }
  }
}

# ---------------- NETWORK RULE COLLECTIONS ----------------
resource "azurerm_firewall_policy_network_rule_collection" "this" {
  for_each = merge([
    for pk, p in var.config : {
      for ck, c in coalesce(p.network_rules, {}) :
      "${pk}.${ck}" => {
        policy_key = pk
        policy_id  = azurerm_firewall_policy.this[pk].id
        collection = c
      }
    }
  ]...)

  name               = each.key
  firewall_policy_id = each.value.policy_id
  priority           = each.value.collection.priority
  action             = each.value.collection.action

  dynamic "rule" {
    for_each = each.value.collection.rules
    content {
      name                  = rule.value.name
      description           = rule.value.description
      source_addresses      = rule.value.source_addresses
      destination_addresses = rule.value.destination_addresses
      destination_ports     = rule.value.destination_ports
      protocols             = rule.value.protocols
    }
  }
}

# ---------------- NAT RULE COLLECTIONS ----------------
resource "azurerm_firewall_policy_nat_rule_collection" "this" {
  for_each = merge([
    for pk, p in var.config : {
      for ck, c in coalesce(p.nat_rules, {}) :
      "${pk}.${ck}" => {
        policy_key = pk
        policy_id  = azurerm_firewall_policy.this[pk].id
        collection = c
      }
    }
  ]...)

  name               = each.key
  firewall_policy_id = each.value.policy_id
  priority           = each.value.collection.priority
  action             = each.value.collection.action

  dynamic "rule" {
    for_each = each.value.collection.rules
    content {
      name                  = rule.value.name
      description           = rule.value.description
      source_addresses      = rule.value.source_addresses
      destination_addresses = rule.value.destination_addresses
      destination_ports     = rule.value.destination_ports
      protocols             = rule.value.protocols
      translated_address    = rule.value.translated_address
      translated_port       = rule.value.translated_port
    }
  }
}
