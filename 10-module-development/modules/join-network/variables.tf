variable "vnet_name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "subnet_names" {
  type = set(string)
}
