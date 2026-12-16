variable "environment" {
  type    = string
  default = "dev"
}

variable "apps" {
  type    = list(string)
  default = ["web", "api", "worker"]
}

variable "regions" {
  type = map(string)
  default = {
    primary = "southeastasia"
    dr      = "eastasia"
  }
}

variable "users" {
  type = map(object({
    is_admin = bool
  }))
  default = {
    alice = { is_admin = true }
    bob   = { is_admin = false }
    carol = { is_admin = true }
  }
}
