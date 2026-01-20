variable "config" {
  type = map(object({
    name                    = string
    target_resource_id      = string
    data_collection_rule_id = string
  }))
}