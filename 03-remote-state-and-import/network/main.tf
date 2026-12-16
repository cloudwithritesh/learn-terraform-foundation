resource "random_pet" "vnet" {
  prefix = "vnet"
  length = 2
}

resource "random_integer" "vlan" {
  min = 100
  max = 999
}

resource "random_shuffle" "subnet" {
  input        = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  result_count = 1
}
