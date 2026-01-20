variable "config" {
  type = map(object({
    name                                = string
    location                            = string
    resource_group_name                 = string
    deploy_log_analytics_agent          = bool
  }))
}