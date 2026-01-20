resource "azurerm_mssql_database" "this" {
  for_each = var.config

  name      = each.value.name
  server_id = each.value.sql_server_id

  auto_pause_delay_in_minutes = lookup(each.value, "auto_pause_delay_in_minutes", null)
  collation                   = lookup(each.value, "collation", null)

  create_mode = lookup(each.value, "import", null) == null? lookup(each.value, "create_mode", "Default"): null

  elastic_pool_id            = lookup(each.value, "elastic_pool_id", null)
  geo_backup_enabled         = lookup(each.value, "geo_backup_enabled", true)
  ledger_enabled             = lookup(each.value, "ledger_enabled", false)
  license_type               = lookup(each.value, "license_type", null)
  maintenance_configuration_name = lookup(each.value, "maintenance_configuration_name", null)
  max_size_gb                = lookup(each.value, "max_size_gb", null)
  min_capacity               = lookup(each.value, "min_capacity", null)
  read_replica_count         = lookup(each.value, "read_replica_count", null)
  read_scale                 = lookup(each.value, "read_scale", false)

  recover_database_id         = lookup(each.value, "recover_database_id", null)
  restore_dropped_database_id = lookup(each.value, "restore_dropped_database_id", null)
  restore_point_in_time       = lookup(each.value, "restore_point_in_time", null)
  sample_name                 = lookup(each.value, "sample_name", null)

  sku_name             = lookup(each.value, "sku_name", null)
  storage_account_type = lookup(each.value, "storage_account_type", null)
  zone_redundant       = lookup(each.value, "zone_redundant", false)

  transparent_data_encryption_enabled                        = lookup(each.value, "transparent_data_encryption_enabled", true)
  transparent_data_encryption_key_automatic_rotation_enabled = lookup(each.value, "transparent_data_encryption_key_automatic_rotation_enabled", true)
  transparent_data_encryption_key_vault_key_id               = lookup(each.value, "transparent_data_encryption_key_vault_key_id", null)

  tags = merge(
    { ResourceName = each.value.name },
    lookup(each.value, "tags", {})
  )

  #-----------------------------------
  # Managed Identity (OPTIONAL)
  #-----------------------------------
  dynamic "identity" {
    for_each = lookup(each.value, "identity", null) != null ? [each.value.identity] : []

    content {
      type         = identity.value.type
      identity_ids = lookup(identity.value, "identity_ids", null)
    }
  }

  #-----------------------------------
  # Import Database (OPTIONAL)
  #-----------------------------------
  dynamic "import" {
    for_each = lookup(each.value, "import", null) != null ? [each.value.import] : []

    content {
      administrator_login          = import.value.administrator_login
      administrator_login_password = import.value.administrator_login_password
      authentication_type          = import.value.authentication_type
      storage_key                  = import.value.storage_key
      storage_key_type             = import.value.storage_key_type
      storage_uri                  = import.value.storage_uri
      storage_account_id           = import.value.storage_account_id
    }
  }

  #-----------------------------------
  # Long Term Retention (OPTIONAL)
  #-----------------------------------
  dynamic "long_term_retention_policy" {
    for_each = lookup(each.value, "long_term_retention_policy", null) != null? [each.value.long_term_retention_policy]: []

    content {
      weekly_retention  = long_term_retention_policy.value.weekly_retention
      monthly_retention = long_term_retention_policy.value.monthly_retention
      yearly_retention  = long_term_retention_policy.value.yearly_retention
      week_of_year      = long_term_retention_policy.value.week_of_year
    }
  }

  #-----------------------------------
  # Short Term Retention (OPTIONAL)
  #-----------------------------------
  dynamic "short_term_retention_policy" {
    for_each = lookup(each.value, "short_term_retention_policy", null) != null? [each.value.short_term_retention_policy]: []

    content {
      retention_days           = short_term_retention_policy.value.retention_days
      backup_interval_in_hours = short_term_retention_policy.value.backup_interval_in_hours
    }
  }

  #-----------------------------------
  # Threat Detection (OPTIONAL)
  #-----------------------------------
  dynamic "threat_detection_policy" {
    for_each = lookup(each.value, "threat_detection_policy", null) != null? [each.value.threat_detection_policy]: []

    content {
      state                      = threat_detection_policy.value.state
      disabled_alerts            = threat_detection_policy.value.disabled_alerts
      email_account_admins       = threat_detection_policy.value.email_account_admins
      email_addresses            = threat_detection_policy.value.email_addresses
      retention_days             = threat_detection_policy.value.retention_days
      storage_endpoint           = threat_detection_policy.value.storage_endpoint
      storage_account_access_key = threat_detection_policy.value.storage_account_access_key
    }
  }

  lifecycle {
    precondition {
      condition = (
        lookup(each.value, "elastic_pool_id", null) == null ||
        lookup(each.value, "maintenance_configuration_name", null) == null
      )
      error_message = "When using elastic_pool_id, maintenance_configuration_name must be set on the elastic pool, not database."
    }

    ignore_changes = [tags]
  }
}
