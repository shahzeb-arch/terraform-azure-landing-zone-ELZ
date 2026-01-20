variable "rg_name" {
  description = "Resource Group name where the Private DNS Zone will be created"
  type        = string
}
variable "vnet_id" {
  description = "The ID of the Virtual Network to link with the Private DNS Zone"
  type        = string
}
