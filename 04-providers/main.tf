# Demo 1: no provider block needed
resource "random_pet" "name" {
  length = 2
}

# Demo 2: local name that differs from the type
data "http" "terraform_latest" {
  provider = hashicorp-http
  url      = "https://checkpoint-api.hashicorp.com/v1/check/terraform"
}

# Demo 3: aliases
resource "azurerm_resource_group" "primary" {
  name     = "rg-${random_pet.name.id}"
  location = "southeastasia"
}

resource "azurerm_resource_group" "dr" {
  provider = azurerm.dr
  name     = "rg-${random_pet.name.id}-dr"
  location = "eastasia"
}
