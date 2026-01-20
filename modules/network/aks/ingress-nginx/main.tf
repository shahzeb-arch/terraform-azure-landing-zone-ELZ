provider "kubernetes" {
  alias                  = "aks"
  host                   = data.azurerm_kubernetes_cluster.this[keys(var.ingress_nginx)[0]].kube_config[0].host
  client_certificate     = base64decode(data.azurerm_kubernetes_cluster.this[keys(var.ingress_nginx)[0]].kube_config[0].client_certificate)
  client_key             = base64decode(data.azurerm_kubernetes_cluster.this[keys(var.ingress_nginx)[0]].kube_config[0].client_key)
  cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.this[keys(var.ingress_nginx)[0]].kube_config[0].cluster_ca_certificate)
}
data "azurerm_kubernetes_cluster" "this" {
  for_each = var.ingress_nginx

  name                = each.value.cluster_name
  resource_group_name = each.value.resource_group
}


resource "kubernetes_namespace" "this" {
  for_each = {
    for k, v in var.ingress_nginx : k => v
    if v.create_namespace
  }

  provider = kubernetes.aks

  metadata {
    name = each.value.namespace
  }
}

resource "helm_release" "nginx" {
  for_each = var.ingress_nginx

  name       = each.value.name
  namespace  = each.value.namespace
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  version    = "4.9.0"

  create_namespace = each.value.create_namespace

  values = [
    yamlencode({
      controller = {
        replicaCount = each.value.replica_count

        service = {
          annotations = merge(
            each.value.internal_lb ? {
              "service.beta.kubernetes.io/azure-load-balancer-internal" = "true"
            } : {},
            each.value.load_balancer_ip != null ? {
              "service.beta.kubernetes.io/azure-load-balancer-ipv4" = each.value.load_balancer_ip
            } : {}
          )
        }
      }
    })
  ]

  depends_on = [
    kubernetes_namespace.this
  ]
}
