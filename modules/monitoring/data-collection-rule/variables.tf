variable "config" {
  type = map(object({
    name                                = string
    location                            = string
    resource_group_name                 = string
    subnet_name                         = string
    subnet_virtual_network_name         = string
    subnet_resource_group_name          = string
  }))
  default = {
    "name" = {
      name                                = "devtest-nic1"
      location                            = "Central India"
      resource_group_name                 = "dev-rg-001"
      subnet_name                         = "dev-subnet-001"
      subnet_virtual_network_name         = "dev-vnet-001"
      subnet_resource_group_name          = "dev-rg-001"
    }
  }
}