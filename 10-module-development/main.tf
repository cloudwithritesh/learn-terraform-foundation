resource "azurerm_resource_group" "this" {
  name     = "rg-modules-demo"
  location = var.location
}

# Demo 3: use a resource group that already exists
# data "azurerm_resource_group" "this" {
#   name = "rg-existing"
# }

locals {
  resource_group = azurerm_resource_group.this
}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

module "network" {
  source = "./modules/network"

  name           = "modules-demo"
  resource_group = local.resource_group
  address_space  = "10.20.0.0/16"

  subnets = {
    app  = { prefix = "10.20.1.0/24", service_endpoints = ["Microsoft.Storage"] }
    data = { prefix = "10.20.2.0/24", service_endpoints = [] }
  }
}

module "storage" {
  source = "./modules/private-storage"

  name            = "stmod${random_string.suffix.result}"
  resource_group  = local.resource_group
  containers      = ["logs", "uploads"]
  allowed_subnets = [module.network.subnets["app"]]
}
