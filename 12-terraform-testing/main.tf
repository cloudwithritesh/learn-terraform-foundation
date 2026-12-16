data "azurerm_client_config" "current" {}

locals {
  is_prod = var.environment == "prod"
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${var.name_prefix}-${var.environment}${var.suffix}"
  location = var.location
}

resource "azurerm_storage_account" "this" {
  name                     = "st${var.name_prefix}${var.environment}${var.suffix}"
  resource_group_name      = azurerm_resource_group.this.name
  location                 = azurerm_resource_group.this.location
  account_tier             = "Standard"
  account_replication_type = local.is_prod ? "GRS" : "LRS"
  min_tls_version          = "TLS1_2"

  blob_properties {
    versioning_enabled = local.is_prod
  }

  tags = {
    environment = var.environment
    deployed_by = data.azurerm_client_config.current.object_id
  }

  lifecycle {
    postcondition {
      condition     = startswith(self.primary_blob_endpoint, "https://")
      error_message = "Blob endpoint must use HTTPS."
    }
  }
}

resource "azurerm_storage_container" "data" {
  name               = "data"
  storage_account_id = azurerm_storage_account.this.id
}
