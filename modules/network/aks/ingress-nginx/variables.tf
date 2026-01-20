variable "ingress_nginx" {
  description = "NGINX ingress controller configs"
  type = map(object({
    name              = string
    namespace         = optional(string, "ingress-nginx")
    cluster_name      = string
    resource_group    = string
    create_namespace  = optional(bool, true)
    replica_count     = optional(number, 2)
    internal_lb       = optional(bool, false)
    load_balancer_ip  = optional(string)
    tags              = map(string)
  }))
}
