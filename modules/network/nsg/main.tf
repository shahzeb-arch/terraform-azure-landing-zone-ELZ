data "azurerm_resource_group" "rg" {
  for_each = var.config
  name     = each.value.resource_group_name
}

resource "azurerm_network_security_group" "this" {
  for_each = var.config

  name                = each.value.name
  location            = coalesce(each.value.location, data.azurerm_resource_group.rg[each.key].location)
  resource_group_name = each.value.resource_group_name

  tags = merge(
    {
      Environment = "dev"
      Owner       = "Shahzeb"
      ManagedBy   = "Terraform"
      Component   = "Network"
    },
    each.value.tags
  )
}

# ---- MULTIPLE RULES ----
resource "azurerm_network_security_rule" "this" {
  for_each = merge([
    for nsg_key, nsg in var.config : {
      for rule_key, rule in nsg.rules :
      "${nsg_key}.${rule_key}" => {
        nsg_name            = nsg.name
        resource_group_name = nsg.resource_group_name
        rule                = rule
      }
    }
  ]...)

  name                        = each.value.rule.name
  priority                    = each.value.rule.priority
  direction                   = each.value.rule.direction
  access                      = each.value.rule.access
  protocol                    = each.value.rule.protocol
  source_port_range           = each.value.rule.source_port_range
  destination_port_range      = each.value.rule.destination_port_range
  source_address_prefix       = each.value.rule.source_address_prefix
  destination_address_prefix  = each.value.rule.destination_address_prefix
  description                 = each.value.rule.description

  resource_group_name         = each.value.resource_group_name
  network_security_group_name = each.value.nsg_name
}
