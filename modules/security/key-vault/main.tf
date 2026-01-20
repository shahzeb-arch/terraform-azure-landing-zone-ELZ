
# Azure Key Vault

resource "azurerm_key_vault" "kv" {
  for_each = var.config

  name                = lower("kv-${each.value.name}")
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  tenant_id           = each.value.tenant_id
  sku_name            = each.value.sku_name

  enabled_for_deployment          = lookup(each.value, "enabled_for_deployment", false)
  enabled_for_disk_encryption     = lookup(each.value, "enabled_for_disk_encryption", false)
  enabled_for_template_deployment = lookup(each.value, "enabled_for_template_deployment", false)

  soft_delete_retention_days = lookup(each.value, "soft_delete_retention_days", 90)
  purge_protection_enabled  = lookup(each.value, "purge_protection_enabled", true)
  rbac_authorization_enabled = lookup(each.value, "rbac_authorization_enabled", true)

  tags = merge(
    { ResourceName = lower("kv-${each.value.name}") },
    lookup(each.value, "tags", {})
  )


  # Network ACLs (OPTIONAL)
 
  dynamic "network_acls" {
    for_each = lookup(each.value, "network_acls", null) != null? [each.value.network_acls]: []

    content {
      bypass                     = network_acls.value.bypass
      default_action             = network_acls.value.default_action
      ip_rules                   = lookup(network_acls.value, "ip_rules", null)
      virtual_network_subnet_ids = lookup(network_acls.value, "virtual_network_subnet_ids", null)
    }
  }

  
  # Access Policies (OPTIONAL – legacy mode)

  dynamic "access_policy" {
    for_each = lookup(each.value, "access_policies", {})

    content {
      tenant_id               = each.value.tenant_id
      object_id               = access_policy.value.object_id
      key_permissions         = lookup(access_policy.value, "key_permissions", [])
      secret_permissions      = lookup(access_policy.value, "secret_permissions", [])
      certificate_permissions = lookup(access_policy.value, "certificate_permissions", [])
      storage_permissions     = lookup(access_policy.value, "storage_permissions", [])
    }
  }

  
  # Certificate Contacts (OPTIONAL)

  dynamic "contact" {
    for_each = lookup(each.value, "certificate_contacts", [])

    content {
      email = contact.value.email
      name  = lookup(contact.value, "name", null)
      phone = lookup(contact.value, "phone", null)
    }
  }

  lifecycle {
    ignore_changes = [
      tags
    ]
  }
}
