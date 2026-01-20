resource "azurerm_logic_app_standard" "this" {
  for_each = var.logic_apps

  # -----------------------
  # Basic
  # -----------------------
  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  app_service_plan_id        = each.value.service_plan_id
  storage_account_name       = each.value.storage_account_name
  storage_account_access_key = each.value.storage_account_key
  storage_account_share_name = each.value.storage_share_name

  enabled      = each.value.enabled
  https_only  = each.value.https_only
  tags        = {}

  public_network_access = each.value.public_network_enabled ? "Enabled" : "Disabled"

  app_settings = each.value.app_settings

  # -----------------------
  # Identity (IGNORE if null)
  # -----------------------
  dynamic "identity" {
    for_each = each.value.identity != null ? { this = each.value.identity } : {}

    content {
      type         = identity.value.type
      identity_ids = lookup(identity.value, "identity_ids", null)
    }
  }

  # -----------------------
  # Site Config (IGNORE if null)
  # -----------------------
  dynamic "site_config" {
    for_each = each.value.site_config != null ? { this = each.value.site_config } : {}

    content {
      always_on      = lookup(site_config.value, "always_on", null)
      ftps_state     = lookup(site_config.value, "ftps_state", null)
      http2_enabled = lookup(site_config.value, "http2_enabled", null)

      min_tls_version = (
        lookup(site_config.value, "min_tls_version", "1.2") == "1.0" ||
        lookup(site_config.value, "min_tls_version", "1.2") == "1.1"
      ) ? "1.2" : lookup(site_config.value, "min_tls_version", "1.2")

      # -----------------------
      # CORS (IGNORE if not provided)
      # -----------------------
      dynamic "cors" {
        for_each = lookup(site_config.value, "cors", [])

        content {
          allowed_origins     = cors.value.allowed_origins
          support_credentials = cors.value.support_credentials
        }
      }

      # -----------------------
      # IP Restriction (IGNORE if not provided)
      # -----------------------
      dynamic "ip_restriction" {
        for_each = lookup(site_config.value, "ip_restriction", [])

        content {
          name       = ip_restriction.value.name
          priority   = ip_restriction.value.priority
          action     = ip_restriction.value.action
          ip_address = ip_restriction.value.ip_address
        }
      }
    }
  }
}
