variable "keys" {
  type = map(object({
    name = string

    key_vault_name                  = string
    key_vault_resource_group_name   = string

    key_type = string
    key_size = optional(number)
    curve    = optional(string)

    key_opts = optional(list(string))

    not_before_date = optional(string)
    expiration_date = optional(string)

    tags = optional(map(string))

    rotation_policy = optional(object({
      expire_after         = optional(string)
      notify_before_expiry = optional(string)

      automatic = optional(object({
        time_after_creation = optional(string)
        time_before_expiry  = optional(string)
      }))
    }))
  }))
}
