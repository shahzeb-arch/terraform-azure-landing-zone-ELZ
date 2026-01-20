variable "aks_clusters" {
  description = "AKS clusters configuration"
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    dns_prefix          = string

    kubernetes_version  = optional(string)
    private_cluster     = optional(bool, false)

    default_node_pool = object({
      name       = string
      vm_size    = string
      node_count = number
      subnet_id  = string
    })

    identity = object({
      type         = string # SystemAssigned or UserAssigned
      identity_ids = optional(list(string))
    })

    network_profile = object({
      network_plugin     = string # azure
      network_policy     = string # azure
      service_cidr       = string
      dns_service_ip     = string
      docker_bridge_cidr = string
    })

    log_analytics_workspace_id = optional(string)

    tags = map(string)
  }))
}
