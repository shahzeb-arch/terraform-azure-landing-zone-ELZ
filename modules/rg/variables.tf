variable "rgs" {
  description = "Resource groups to create"
  type        = map(object({
    name     = string
    location = string
    tags     = optional(map(string))
  }))
}