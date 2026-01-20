variable "traffic_managers" {
  description = "Traffic Manager profiles"
  type = map(object({
    name                = string
    resource_group_name = string

    routing_method = string # Performance | Priority | Weighted | Geographic | MultiValue
    ttl            = optional(number, 60)

    monitor = object({
      protocol                     = string # HTTP | HTTPS | TCP
      port                         = number
      path                         = optional(string)
      interval_in_seconds          = optional(number, 30)
      timeout_in_seconds           = optional(number, 10)
      tolerated_number_of_failures = optional(number, 3)
    })

    endpoints = map(object({
      type   = string # azure | external | nested
      target = string

      priority = optional(number)
      weight   = optional(number)
      location = optional(string)
      enabled  = optional(bool, true)
    }))
  }))
}


resource "azurerm_traffic_manager_azure_endpoint" "this" {
  for_each = {
    for e in local.traffic_manager_endpoints :
    e.key => e
    if e.ep_value.type == "azure"
  }

  name               = each.value.key
  profile_id         = azurerm_traffic_manager_profile.this[each.value.tm_key].id
  target_resource_id = each.value.ep_value.target

  priority = lookup(each.value.ep_value, "priority", null)
  weight   = lookup(each.value.ep_value, "weight", null)
  enabled  = lookup(each.value.ep_value, "enabled", true)
}

resource "azurerm_traffic_manager_external_endpoint" "this" {
  for_each = {
    for e in local.traffic_manager_endpoints :
    e.key => e
    if e.ep_value.type == "external"
  }

  name       = each.value.key
  profile_id = azurerm_traffic_manager_profile.this[each.value.tm_key].id
  target     = each.value.ep_value.target

  priority = lookup(each.value.ep_value, "priority", null)
  weight   = lookup(each.value.ep_value, "weight", null)
  enabled  = lookup(each.value.ep_value, "enabled", true)
}
# resource "azurerm_traffic_manager_nested_endpoint" "this" {
#   for_each = {
#     for e in local.traffic_manager_endpoints :
#     e.key => e
#     if e.ep_value.type == "nested"
#   }

#   name       = each.value.key
#   profile_id = azurerm_traffic_manager_profile.this[each.value.tm_key].id
#   target     = each.value.ep_value.target

#   priority = lookup(each.value.ep_value, "priority", null)
#   weight   = lookup(each.value.ep_value, "weight", null)
#   enabled  = lookup(each.value.ep_value, "enabled", true)
# }
# resource "azurerm_traffic_manager_profile" "this" {
#   for_each = var.traffic_managers

#   name                = each.value.name
#   resource_group_name = each.value.resource_group_name

#   traffic_routing_method = each.value.routing_method
#   ttl                    = each.value.ttl

#   monitor_config {
#     protocol                     = each.value.monitor.protocol
#     port                         = each.value.monitor.port
#     path                         = lookup(each.value.monitor, "path", null)
#     interval_in_seconds          = each.value.monitor.interval_in_seconds
#     timeout_in_seconds           = each.value.monitor.timeout_in_seconds
#     tolerated_number_of_failures = each.value.monitor.tolerated_number_of_failures
#   }
# }

