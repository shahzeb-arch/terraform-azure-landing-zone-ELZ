variable "config" {
  type = map(object({
    firewall_name        = string
    firewall_rg_name     = string
    firewall_policy_id  = string
  }))
}
