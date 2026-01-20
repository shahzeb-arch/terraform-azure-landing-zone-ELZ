# ---------------------------------
# Key Vault lookup (DATA BLOCK)
# ---------------------------------
data "azurerm_key_vault" "kv" {
  for_each = var.keys

  name                = each.value.key_vault_name
  resource_group_name = each.value.key_vault_resource_group_name
}

# ---------------------------------
# Key Vault Key with Rotation
# ---------------------------------
resource "azurerm_key_vault_key" "this" {
  for_each = var.keys

  name         = each.value.name
  key_vault_id = data.azurerm_key_vault.kv[each.key].id

  key_type = each.value.key_type
  key_size = each.value.key_size
  curve    = each.value.curve
  key_opts = each.value.key_opts

  not_before_date = each.value.not_before_date
  expiration_date = each.value.expiration_date

  tags = merge(
    { ResourceName = each.value.name },
    each.value.tags
  )

  # ----------------------------
  # Rotation Policy (OPTIONAL)
  # ----------------------------
  dynamic "rotation_policy" {
    for_each = each.value.rotation_policy != null ? [each.value.rotation_policy] : []

    content {
      expire_after         = rotation_policy.value.expire_after
      notify_before_expiry = rotation_policy.value.notify_before_expiry

      dynamic "automatic" {
        for_each = rotation_policy.value.automatic != null ? [rotation_policy.value.automatic] : []

        content {
          time_after_creation = automatic.value.time_after_creation
          time_before_expiry  = automatic.value.time_before_expiry
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [tags]
  }
}
