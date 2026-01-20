variable "config" {
  description = "Configuration for the Key Vault Secret"
  type        = map(object({
    name         = string
    key_vault_id = string

    value    = optional(string)
    value_wo = optional(string)
    value_wo_version = optional(string)

    content_type     = optional(string)
    not_before_date  = optional(string)
    expiration_date  = optional(string)

    tags = optional(map(string))
  }))
}