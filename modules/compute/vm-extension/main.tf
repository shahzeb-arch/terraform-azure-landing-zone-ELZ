########################################
# Read existing Virtual Machines
########################################
data "azurerm_virtual_machine" "vm" {
  for_each = {
    for k, v in var.config :
    k => v
    if v.deploy_log_analytics_agent == true
  }

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
}

########################################
# Azure Monitor Agent – Linux
########################################
resource "azurerm_virtual_machine_extension" "ama_linux" {
  for_each = {
    for k, v in data.azurerm_virtual_machine.vm :
    k => v
    if lower(v.os_profile[0].linux_config != null ? "linux" : "") == "linux"
  }

  name                 = "AzureMonitorLinuxAgent"
  virtual_machine_id   = each.value.id
  publisher            = "Microsoft.Azure.Monitor"
  type                 = "AzureMonitorLinuxAgent"
  type_handler_version = "1.0"
  auto_upgrade_minor_version = true
}

########################################
# Azure Monitor Agent – Windows
########################################
resource "azurerm_virtual_machine_extension" "ama_windows" {
  for_each = {
    for k, v in data.azurerm_virtual_machine.vm :
    k => v
    if lower(v.os_profile[0].windows_config != null ? "windows" : "") == "windows"
  }

  name                 = "AzureMonitorWindowsAgent"
  virtual_machine_id   = each.value.id
  publisher            = "Microsoft.Azure.Monitor"
  type                 = "AzureMonitorWindowsAgent"
  type_handler_version = "1.0"
  auto_upgrade_minor_version = true
}
