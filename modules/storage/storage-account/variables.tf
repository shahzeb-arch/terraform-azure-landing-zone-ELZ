variable "config" {
  description = "Configuration for the storage account"
  type = map(object({
    name                                = string
    resource_group_name                 = string
    location                            = string
    account_kind                        = string
    account_tier                        = string
    account_replication_type            = string
    access_tier                         = optional(string)
    https_traffic_only_enabled          = optional(bool, true)
    public_network_access_enabled       = optional(bool, true)
    infrastructure_encryption_enabled   = optional(bool, false)
    allow_nested_items_to_be_public     = optional(bool, false)
    min_tls_version                     = optional(string, "TLS1_2")
    is_hns_enabled                      = optional(bool, false)
    sftp_enabled                        = optional(bool, false)
    shared_access_key_enabled           = optional(bool, true)
    identity                            = optional(object({
      type         = string
      identity_ids = optional(list(string))
    }))
    network_rules                       = optional(object({
      default_action             = string
      bypass                     = list(string)
      ip_rules                   = list(string)
      virtual_network_subnet_ids = list(string)
    }))
    blob_properties                     = optional(object({
      versioning_enabled       = bool
      change_feed_enabled      = bool
      last_access_time_enabled = bool
      delete_retention_policy  = object({
        days : number
      })
    }))
  }))
}