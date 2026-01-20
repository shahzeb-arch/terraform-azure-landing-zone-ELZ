variable "config" {
  type = map(object({
    name                = string
    resource_group_name = string
    location            = string
    api                 = string # mongo | sql

    consistency = object({
      level = string
    })

    geo_locations = list(object({
      location = string
      priority = number
    }))

    mongo_db = optional(object({
      name = string
      collections = list(object({
        name      = string
        shard_key = string
      }))
    }))

    tags = map(string)
  }))
}
