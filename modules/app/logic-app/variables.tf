variable "logic_apps" {
  description = "Map of Logic App Standard configurations"
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string

    service_plan_id          = string
    storage_account_name     = string
    storage_account_key      = string
    storage_share_name       = string

    enabled                = optional(bool, true)
    https_only             = optional(bool, true)
    public_network_enabled = optional(bool, true)

    app_settings = optional(map(string), {})

    identity = optional(object({
      type         = string                 # SystemAssigned | UserAssigned
      identity_ids = optional(list(string))
    }))

    site_config = optional(object({
      always_on       = optional(bool)
      ftps_state      = optional(string)
      http2_enabled   = optional(bool)
      min_tls_version = optional(string)

      cors = optional(list(object({
        allowed_origins     = list(string)
        support_credentials = bool
      })))

      ip_restriction = optional(list(object({
        name       = string
        priority   = number
        action     = string
        ip_address = string
      })))
    }))
  }))
}
