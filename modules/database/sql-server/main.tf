########################################
# Azure SQL Server (Logical Server)
########################################
resource "azurerm_mssql_server" "this" {
  for_each = var.config

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location

  version                              = each.value.server_version
  administrator_login                  = each.value.administrator_login
  administrator_login_password         = each.value.administrator_login_password
  connection_policy                    = each.value.connection_policy
  minimum_tls_version                  = "1.2"
  public_network_access_enabled        = each.value.public_network_access_enabled
  outbound_network_restriction_enabled = each.value.outbound_network_restriction_enabled

  express_vulnerability_assessment_enabled     = each.value.express_vulnerability_assessment_enabled
  transparent_data_encryption_key_vault_key_id = each.value.transparent_data_encryption_key_vault_key_id
  primary_user_assigned_identity_id            = each.value.primary_user_assigned_identity_id

  tags = merge(
    { ResourceName = each.value.name },
    lookup(each.value, "tags", {})
  )

  ########################################
  # Azure AD Administrator (OPTIONAL)
  ########################################
  dynamic "azuread_administrator" {
    for_each = lookup(each.value, "azuread_administrator", null) != null? [each.value.azuread_administrator]: []

    content {
      login_username              = azuread_administrator.value.login_username
      object_id                   = azuread_administrator.value.object_id
      tenant_id                   = azuread_administrator.value.tenant_id
      azuread_authentication_only = azuread_administrator.value.azuread_authentication_only
    }
  }

  ########################################
  # Managed Identity (OPTIONAL)
  ########################################
  dynamic "identity" {
    for_each = lookup(each.value, "identity", null) != null? [each.value.identity]: []

    content {
      type         = identity.value.type
      identity_ids = lookup(identity.value, "identity_ids", null)
    }
  }

  lifecycle {
    ignore_changes = [tags]
  }
}
