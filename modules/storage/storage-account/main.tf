
# Storage Account

resource "azurerm_storage_account" "stg" {
  for_each = var.config

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location

  account_kind             = each.value.account_kind
  account_tier             = each.value.account_tier
  account_replication_type = each.value.account_replication_type
  access_tier = (
    each.value.account_kind == "BlockBlobStorage" && each.value.account_tier == "Premium"
    ? null
    : lookup(each.value, "access_tier", null)
  )

  https_traffic_only_enabled        = lookup(each.value, "https_traffic_only_enabled", true)
  public_network_access_enabled     = lookup(each.value, "public_network_access_enabled", true)
  infrastructure_encryption_enabled = lookup(each.value, "infrastructure_encryption_enabled", false)
  allow_nested_items_to_be_public   = lookup(each.value, "allow_nested_items_to_be_public", false)
  min_tls_version                   = lookup(each.value, "min_tls_version", "TLS1_2")
  is_hns_enabled                    = lookup(each.value, "is_hns_enabled", false)
  sftp_enabled                      = lookup(each.value, "sftp_enabled", false)
  shared_access_key_enabled         = lookup(each.value, "shared_access_key_enabled", true)

  tags = merge(
    { ResourceName = each.value.name },
    lookup(each.value, "tags", {})
  )


  # Identity (OPTIONAL)

  dynamic "identity" {
    for_each = lookup(each.value, "identity", null) != null ? [each.value.identity] : []

    content {
      type         = identity.value.type
      identity_ids = lookup(identity.value, "identity_ids", null)
    }
  }


  # Network Rules (OPTIONAL)
 
  dynamic "network_rules" {
    for_each = lookup(each.value, "network_rules", null) != null? [each.value.network_rules]: []

    content {
      default_action             = network_rules.value.default_action
      bypass                     = network_rules.value.bypass
      ip_rules                   = network_rules.value.ip_rules
      virtual_network_subnet_ids = network_rules.value.virtual_network_subnet_ids
    }
  }

 
  # Blob Properties (OPTIONAL)
 
  dynamic "blob_properties" {
    for_each = lookup(each.value, "blob_properties", null) != null? [each.value.blob_properties]: []

    content {
      versioning_enabled       = blob_properties.value.versioning_enabled
      change_feed_enabled      = blob_properties.value.change_feed_enabled
      last_access_time_enabled = blob_properties.value.last_access_time_enabled

      dynamic "delete_retention_policy" {
        for_each = blob_properties.value.delete_retention_policy != null? [blob_properties.value.delete_retention_policy] : []

        content {
          days = delete_retention_policy.value.days
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [
      static_website,
      queue_properties
    ]
  }
}


# Storage Account Local Users (OPTIONAL)

resource "azurerm_storage_account_local_user" "stg-localuser" {
  for_each = {
    for k, v in var.config :
    k => v.local_users
    if lookup(v, "local_users", null) != null
  }

  name               = each.value.name
  storage_account_id = azurerm_storage_account.this[each.key].id
  home_directory     = each.value.home_directory

  ssh_key_enabled      = each.value.ssh_key_enabled
  ssh_password_enabled = each.value.ssh_password_enabled
}


# Customer Managed Key (OPTIONAL)

resource "azurerm_storage_account_customer_managed_key" "stg-cmk" {
  for_each = {
    for k, v in var.config :
    k => v.customer_managed_key
    if lookup(v, "customer_managed_key", null) != null
  }

  storage_account_id        = azurerm_storage_account.this[each.key].id
  key_name                  = each.value.key_name
  key_vault_id              = each.value.key_vault_resource_id
  key_version               = lookup(each.value, "key_version", null)
  user_assigned_identity_id = lookup(each.value, "user_assigned_identity_id", null)
}


# Role Assignments (OPTIONAL)

# resource "azurerm_role_assignment" "storage" {
#   for_each = {
#     for k, v in var.config :
#     for rk, rv in lookup(v, "role_assignments", {}) :
#     "${k}.${rk}" => {
#       sa_key = k
#       role   = rv
#     }
#   }

#   scope                = azurerm_storage_account.this[each.value.sa_key].id
#   principal_id         = each.value.role.principal_id
#   role_definition_name = each.value.role.role_definition_name
# }
