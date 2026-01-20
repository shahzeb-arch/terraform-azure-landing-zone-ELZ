output "aks_cluster_ids" {
  value = {
    for k, v in azurerm_kubernetes_cluster.this :
    k => v.id
  }
}

output "aks_kube_configs" {
  sensitive = true
  value = {
    for k, v in azurerm_kubernetes_cluster.this :
    k => v.kube_config_raw
  }
}
