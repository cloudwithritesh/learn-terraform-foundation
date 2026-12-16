variable "name" {
  type = string
}

variable "resource_group" {
  type = object({
    name     = string
    location = string
  })
}

variable "address_space" {
  type = string
}

variable "subnets" {
  type = map(object({
    prefix            = string
    service_endpoints = optional(list(string), [])
  }))
}
