variable "config" {
  type = map(object({
    # ----------------
    # Core VM
    # ----------------
    name                = string
    resource_group_name = string
    location            = string
    virtual_machine_size = string

    # ----------------
    # NICs (flatten pattern)
    # ----------------
    nic_names = list(string)

    # ----------------
    # Auth
    # ----------------
    admin_username                  = string
    admin_password                  = optional(string)
    admin_ssh_key_data              = optional(string)
    disable_password_authentication = bool

    # ----------------
    # Image
    # ----------------
    source_image_id = optional(string)

    custom_image = optional(object({
      publisher = string
      offer     = string
      sku       = string
      version   = string
    }))

    marketplace_image = optional(object({
      publisher = string
      offer     = string
      sku       = string
      version   = string
    }))

    # ----------------
    # OS Disk
    # ----------------
    os_disk_caching              = string
    os_disk_storage_account_type = string
    disk_size_gb                 = number
    disk_encryption_set_id       = optional(string)

    # ----------------
    # Security / Platform
    # ----------------
    enable_encryption_at_host = bool

    managed_identity_type = optional(string)
    managed_identity_ids  = optional(list(string))

    # ----------------
    # Boot diagnostics
    # ----------------
    enable_boot_diagnostics = optional(bool, false)
    storage_account_uri     = optional(string)

    # ----------------
    # Tags
    # ----------------
    tags = optional(map(string))
  }))
}
