output "bastion_ids" {
  value = {
    for k, v in azurerm_bastion_host.this :
    k => v.id
  }
}

output "bastion_public_ips" {
  value = {
    for k, v in azurerm_public_ip.this :
    k => v.ip_address
  }
}
