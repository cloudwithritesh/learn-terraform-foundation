variable "name" {
  type = string
}

variable "port" {
  type    = number
  default = 8080
}

variable "replicas" {
  type    = number
  default = 1
}

variable "environment" {
  type    = string
  default = "dev"
}
