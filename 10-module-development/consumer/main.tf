variable "location" {
  type    = string
  default = "southeastasia"
}

resource "azurerm_resource_group" "this" {
  name     = "rg-modules-consumer"
  location = var.location
}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

module "network" {
  source = "../modules/join-network"

  vnet_name           = "vnet-modules-demo"
  resource_group_name = "rg-modules-demo"
  subnet_names        = ["app"]
}

module "storage" {
  source = "../modules/private-storage"

  name            = "stcon${random_string.suffix.result}"
  resource_group  = azurerm_resource_group.this
  allowed_subnets = [module.network.subnets["app"]]
}

output "storage_account" {
  value = module.storage.name
}
