variable "policy_assignments" {
  type = map(object({
    management_group_name = string
    policy_display_name   = string
    name                  = string
    display_name          = string
    description           = optional(string)
    parameters            = optional(map(string))
    identity_type         = optional(string)
    identity_ids          = optional(list(string))
  }))
}