provider "azurerm" {
  features {}
}

locals {
  tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "terraform"
  })
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${var.name}-${var.environment}"
  location = var.location
  tags     = local.tags

  # Demo 5: tags another tool owns
  # lifecycle {
  #   ignore_changes = [tags["costcenter"]]
  # }
}

resource "azurerm_virtual_network" "this" {
  name                = "vnet-${var.name}-${var.environment}"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  address_space       = [var.address_space]
  tags                = local.tags
}
