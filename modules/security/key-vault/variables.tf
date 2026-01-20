variable "config" {
  description = "Configuration for the Key Vault"
  type        = map(object({
    name = string
    location = string
    resource_group_name = string
    tenant_id = string
    sku_name = string

    enabled_for_deployment          = optional(bool)
    enabled_for_disk_encryption     = optional(bool)
    enabled_for_template_deployment = optional(bool)

    soft_delete_retention_days = optional(number)
    purge_protection_enabled  = optional(bool)
    rbac_authorization_enabled = optional(bool)

    network_acls = optional(object({
      bypass                     = string
      default_action             = string
      ip_rules                   = list(string)
      virtual_network_subnet_ids = list(string)
    }))

    access_policies = optional(map(object({
      object_id               = string
      key_permissions         = list(string)
      secret_permissions      = list(string)
      certificate_permissions = list(string)
      storage_permissions     = list(string)
    })))

    certificate_contacts = optional(list(object({
      email = string
      name  = optional(string)
      phone = optional(string)
    })))

  }))

  
}