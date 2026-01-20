variable "config" {
  type = map(object({
    name                = string
    resource_group_name = string
    location            = string

    sku                          = optional(string, "Standard")
    storage_mode_type            = optional(string, "GeoRedundant")
    soft_delete_enabled          = optional(bool, true)
    public_network_access_enabled = optional(bool, true)

    cross_region_restore_enabled       = optional(bool, false)
    classic_vmware_replication_enabled = optional(bool, false)
    immutability                       = optional(string)

    # 🔐 Customer Managed Key (OPTIONAL)
    customer_managed_key = optional(object({
      key_id = string
      user_assigned_identity = optional(object({
        resource_id = string
      }))
    }))

    # 🪪 Managed Identity (OPTIONAL)
    identity = optional(object({
      type         = string # SystemAssigned | UserAssigned | SystemAssigned, UserAssigned
      identity_ids = optional(list(string))
    }))

    # 📊 Monitoring
    monitoring = optional(object({
      alerts_for_all_job_failures_enabled            = bool
      alerts_for_critical_operation_failures_enabled = bool
    }))

    tags = optional(map(string))
  }))
}
