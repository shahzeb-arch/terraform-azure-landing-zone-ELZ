resource "azurerm_kubernetes_cluster" "this" {
  for_each = var.aks_clusters

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  dns_prefix          = each.value.dns_prefix

  kubernetes_version  = try(each.value.kubernetes_version, null)
  private_cluster_enabled = try(each.value.private_cluster, false)

  ############################
  # Default Node Pool
  ############################
  default_node_pool {
    name       = each.value.default_node_pool.name
    vm_size   = each.value.default_node_pool.vm_size
    node_count = each.value.default_node_pool.node_count
    vnet_subnet_id = each.value.default_node_pool.subnet_id
  }

  ############################
  # Identity (System / User)
  ############################
  identity {
    type         = each.value.identity.type
    identity_ids = try(each.value.identity.identity_ids, null)
  }

  ############################
  # Networking
  ############################
  network_profile {
    network_plugin     = each.value.network_profile.network_plugin
    network_policy     = each.value.network_profile.network_policy
    service_cidr       = each.value.network_profile.service_cidr
    dns_service_ip     = each.value.network_profile.dns_service_ip
    # docker_bridge_cidr = each.value.network_profile.docker_bridge_cidr
  }

  ############################
  # Monitoring (Optional)
  ############################
  oms_agent {
    log_analytics_workspace_id = try(each.value.log_analytics_workspace_id, null)
  }

  tags = each.value.tags
}
