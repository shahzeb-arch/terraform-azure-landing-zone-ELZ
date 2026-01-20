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
