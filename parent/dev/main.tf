module "rg" {
  source = "../../modules/rg"
  rgs = var.rgs

}
module "vnet" {
    depends_on = [ module.rg ]
  source = "../../modules/network/vnet"
  vnets = var.vnets
}

module "subnet" {
    depends_on = [ module.vnet ]
  source = "../../modules/network/subnet"
config = var.subnets
}
module "nic" {
    depends_on = [ module.subnet ]
  source = "../../modules/compute/network-interface"
  config = var.nics
}
module "vms" {
  depends_on = [ module.subnet,module.nic ]
  source = "../../modules/compute/linux-vm"
  config = var.vms
}