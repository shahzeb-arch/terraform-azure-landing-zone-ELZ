resource "azurerm_windows_function_app" "this" {
  for_each = {
    for k, v in var.function_apps : k => v
    if v.os_type == "Windows"
  }

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  service_plan_id     = each.value.service_plan_id

  storage_account_name = each.value.storage_account_name
  app_settings         = each.value.app_settings

  https_only = true
  tags       = each.value.tags

  virtual_network_subnet_id = try(each.value.subnet_id, null)

  dynamic "identity" {
    for_each = each.value.enable_identity ? [1] : []
    content {
      type = "SystemAssigned"
    }
  }

  site_config {
    always_on           = true
    minimum_tls_version = "1.2"
  }
}
