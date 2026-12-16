variable "location" {
  type    = string
  default = "southeastasia"
}

variable "name" {
  type    = string
  default = "gitops-demo"
}

variable "tags" {
  type = map(string)
  default = {
    managed_by = "terraform"
  }
}
