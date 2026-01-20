resource "azurerm_recovery_services_vault" "this" {
  for_each = var.config

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  sku                                = each.value.sku
  storage_mode_type                  = each.value.storage_mode_type
  soft_delete_enabled                = each.value.soft_delete_enabled
  public_network_access_enabled      = each.value.public_network_access_enabled
  cross_region_restore_enabled       = each.value.cross_region_restore_enabled
  classic_vmware_replication_enabled = each.value.classic_vmware_replication_enabled
  immutability                       = each.value.immutability

  # 🔐 Encryption (CMK OPTIONAL)
  dynamic "encryption" {
    for_each = each.value.customer_managed_key != null ? [each.value.customer_managed_key] : []

    content {
      infrastructure_encryption_enabled = true
      key_id                            = encryption.value.key_id
      use_system_assigned_identity      = encryption.value.user_assigned_identity == null
      user_assigned_identity_id         = encryption.value.user_assigned_identity != null? encryption.value.user_assigned_identity.resource_id: null
    }
  }

  # 🪪 Managed Identity (OPTIONAL)
  dynamic "identity" {
    for_each = each.value.identity != null ? [each.value.identity] : []

    content {
      type         = identity.value.type
      identity_ids = identity.value.identity_ids
    }
  }

  # 📊 Monitoring
  dynamic "monitoring" {
    for_each = each.value.monitoring != null ? [each.value.monitoring] : []

    content {
      alerts_for_all_job_failures_enabled            = monitoring.value.alerts_for_all_job_failures_enabled
      alerts_for_critical_operation_failures_enabled = monitoring.value.alerts_for_critical_operation_failures_enabled
    }
  }

  tags = merge(
    {
      ManagedBy = "Terraform"
      Service   = "Backup"
    },
    each.value.tags
  )
}
