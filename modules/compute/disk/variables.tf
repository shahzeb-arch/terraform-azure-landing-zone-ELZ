variable "config" {
  type = map(object({
    name = string
    resource_group_name = string
    location            = string
    storage_account_type = optional(string)
    create_option        = optional(string)
    source_uri           = optional(string)
    source_resource_id   = optional(string)
    image_reference_id   = optional(string)
    disk_size_gb         = number
  }))
} 