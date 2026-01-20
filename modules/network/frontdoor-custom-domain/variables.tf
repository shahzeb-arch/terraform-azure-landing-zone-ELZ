variable "frontdoor" {
  type = object({
    name                = string
    resource_group_name = string

    backends = map(object({
      host_name = string   # App Gateway DNS / Public IP
      priority  = number
      weight    = number
    }))
  })
}



############################
# Common
############################
variable "resource_group_name" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

############################
# Front Door Profile
############################
variable "profile_name" {
  type = string
}

variable "sku_name" {
  type = string
  # Standard_AzureFrontDoor | Premium_AzureFrontDoor
}

############################
# Endpoint
############################
variable "endpoint_name" {
  type = string
}

############################
# Origin Group
############################
variable "origin_group_name" {
  type = string
}

############################
# Backend (App Gateway)
############################
variable "backend_host_name" {
  type = string
  # Example: appgw-prod.eastus.cloudapp.azure.com
}

############################
# Route
############################
variable "route_name" {
  type = string
}

############################
# Custom Domain (Optional)
############################
variable "custom_domain" {
  type = object({
    name         = string
    host_name   = string
    dns_zone_id = string
  })
  default = null
}
