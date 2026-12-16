resource "azurerm_resource_group" "this" {
  name     = "rg-hcp-${var.environment}"
  location = var.location

  tags = {
    environment = var.environment
    owner       = var.owner
  }
}

resource "azurerm_virtual_network" "this" {
  name                = "vnet-hcp-${var.environment}"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  address_space       = ["10.40.0.0/16"]
}
