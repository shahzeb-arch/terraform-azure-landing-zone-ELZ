locals {
  traffic_manager_endpoints = flatten([
    for tm_key, tm in var.traffic_managers : [
      for ep_key, ep in tm.endpoints : {
        key      = "${tm_key}-${ep_key}"
        tm_key   = tm_key
        ep_key   = ep_key
        ep_value = ep
      }
    ]
  ])
}
