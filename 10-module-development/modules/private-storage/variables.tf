variable "name" {
  type = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Storage account names are 3 to 24 lowercase letters and numbers."
  }
}

variable "resource_group" {
  type = object({
    name     = string
    location = string
  })
}

variable "containers" {
  type    = set(string)
  default = []
}

variable "allowed_subnets" {
  type = list(object({
    id                = string
    service_endpoints = list(string)
  }))
}
