resource "azurerm_managed_disk" "disk" {
  for_each = var.config
  name                = each.value.name
  resource_group_name = each.value.resource_group_name

  # you can put the managed disk in another location
  # if you don't specify location, it'll be created in resource group location
  location = each.value.location

  storage_account_type = each.value.storage_account_type
  create_option        = each.value.create_option
  source_uri           = each.value.source_uri
  source_resource_id   = each.value.source_resource_id
  image_reference_id   = each.value.image_reference_id
  disk_size_gb         = each.value.disk_size_gb
  
  disk_iops_read_write = each.value.disk_iops_read_write
  disk_mbps_read_write = each.value.disk_mbps_read_write
  disk_iops_read_only  = each.value.disk_iops_read_only
  disk_mbps_read_only  = each.value.disk_mbps_read_only

}