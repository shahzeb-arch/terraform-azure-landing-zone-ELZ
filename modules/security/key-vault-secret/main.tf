
# Azure Key Vault Secrets

resource "azurerm_key_vault_secret" "kv-secret" {
  for_each = var.config

  name         = each.value.name
  key_vault_id = each.value.key_vault_id


  # Secret Value (one of these is REQUIRED)
 
  value    = lookup(each.value, "value", null)
  value_wo = lookup(each.value, "value_wo", null)

  # Required when using value_wo
  value_wo_version = lookup(each.value, "value_wo_version", null)


  # Optional Metadata
 
  content_type     = lookup(each.value, "content_type", null)
  not_before_date  = lookup(each.value, "not_before_date", null)
  expiration_date  = lookup(each.value, "expiration_date", null)

  tags = merge(
    { ResourceName = each.value.name },
    lookup(each.value, "tags", {})
  )


  # Safety Guard

  lifecycle {
    precondition {
      condition     = each.value.value != null || each.value.value_wo != null
      error_message = "One of `value` or `value_wo` must be specified for Key Vault Secret."
    }
  }
}
