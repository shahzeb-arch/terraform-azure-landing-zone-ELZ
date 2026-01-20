variable "config" {
  type = map(object({
    name = string
    resource_group_name = string
    virtual_machine_name = string
  }))
}