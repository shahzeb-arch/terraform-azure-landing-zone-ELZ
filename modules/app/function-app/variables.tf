variable "function_apps" {
  description = "Function Apps configuration"
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string

    os_type         = string   # Windows | Linux
    service_plan_id = string
    storage_account_name = string

    app_settings = map(string)

    subnet_id       = optional(string)
    enable_identity = bool

    tags = map(string)
  }))
}
