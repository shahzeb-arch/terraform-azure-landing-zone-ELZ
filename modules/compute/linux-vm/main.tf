# data "azurerm_network_interface" "nic" {
#   for_each = var.config
#   name                = each.value.network_interface_name
#   resource_group_name = each.value.resource_group_name
  
# 👉 Jab nested loops chahiye hote hain:
#Pehle list banao
# Phir us list ko map me convert karo
# Isko bolte hain: flatten pattern
locals {
  vm_nics = flatten([
    for vm_key, vm in var.config : [
      for nic_name in vm.network_interface_name : {
        key                 = "${vm_key}-${nic_name}"
        nic_name            = nic_name
        resource_group_name = vm.resource_group_name
      }
    ]
  ])
}
data "azurerm_network_interface" "nic" {
  for_each = { for item in local.vm_nics : item.key => item }
  name                = each.value.nic_name
  resource_group_name = each.value.resource_group_name
}

#-------------------------------------------------
# Linux Virtual Machine
#-------------------------------------------------
resource "azurerm_linux_virtual_machine" "linux_vm" {
  for_each = var.config

  name                = substr(each.value.name, 0, 64)
  resource_group_name = each.value.resource_group_name
  location            = coalesce(each.value.location, data.azurerm_resource_group.rg[each.key].location)
  size                = each.value.virtual_machine_size

  admin_username                  = each.value.admin_username
  disable_password_authentication = each.value.disable_password_authentication

  admin_password = (
    each.value.disable_password_authentication == false
    ? each.value.admin_password
    : null
  )

 network_interface_ids = [
  for k, nic in data.azurerm_network_interface.nic :
  nic.id if nic.vm_key == each.key
]

  provision_vm_agent         = true
  allow_extension_operations = true
  encryption_at_host_enabled = each.value.enable_encryption_at_host

  #-------------------------------------------------
  # Custom Image OR Marketplace Image (EXACT PATTERN)
  #-------------------------------------------------
  source_image_id = each.value.source_image_id != null ? each.value.source_image_id : null

  dynamic "source_image_reference" {
    for_each = each.value.source_image_id != null ? [] : [1]

    content {
      publisher = each.value.custom_image != null ? each.value.custom_image.publisher : each.value.marketplace_image.publisher

      offer = each.value.custom_image != null ? each.value.custom_image.offer : each.value.marketplace_image.offer

      sku = each.value.custom_image != null ? each.value.custom_image.sku : each.value.marketplace_image.sku

      version = each.value.custom_image != null ? each.value.custom_image.version : each.value.marketplace_image.version
    }
  }

  #-------------------------------------------------
  # OS Disk
  #-------------------------------------------------
  os_disk {
    name                 = "${each.value.name}-osdisk"
    caching              = each.value.os_disk_caching
    storage_account_type = each.value.os_disk_storage_account_type
    disk_size_gb         = each.value.disk_size_gb
    disk_encryption_set_id = each.value.disk_encryption_set_id
  }

  #-------------------------------------------------
  # SSH Key (OPTIONAL)
  #-------------------------------------------------
  dynamic "admin_ssh_key" {
    for_each = each.value.disable_password_authentication ? [1] : []
    content {
      username   = each.value.admin_username
      public_key = each.value.admin_ssh_key_data != null ? file(each.value.admin_ssh_key_data) : tls_private_key.rsa[each.key].public_key_openssh
    }
  }

  #-------------------------------------------------
  # Managed Identity (OPTIONAL)
  #-------------------------------------------------
  dynamic "identity" {
    for_each = each.value.managed_identity_type != null ? [1] : []
    content {
      type         = each.value.managed_identity_type
      identity_ids = contains(
        ["UserAssigned", "SystemAssigned, UserAssigned"],
        each.value.managed_identity_type
      ) ? each.value.managed_identity_ids : null
    }
  }

  #-------------------------------------------------
  # Boot Diagnostics (OPTIONAL)
  #-------------------------------------------------
  dynamic "boot_diagnostics" {
    for_each = each.value.enable_boot_diagnostics ? [1] : []
    content {
      storage_account_uri = each.value.storage_account_uri
    }
  }

  lifecycle {
    ignore_changes = [tags]
  }

  tags = merge(
    { ResourceName = each.value.name },
    each.value.tags
  )
}
