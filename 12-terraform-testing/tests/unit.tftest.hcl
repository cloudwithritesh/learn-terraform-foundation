mock_provider "azurerm" {
  source = "./tests/mocks"
}

variables {
  name_prefix = "demo"
}

run "dev_defaults" {
  command = plan

  assert {
    condition     = azurerm_storage_account.this.name == "stdemodev"
    error_message = "Storage account name is ${azurerm_storage_account.this.name}, expected stdemodev."
  }

  assert {
    condition     = azurerm_storage_account.this.account_replication_type == "LRS"
    error_message = "dev should use LRS."
  }

  assert {
    condition     = !azurerm_storage_account.this.blob_properties[0].versioning_enabled
    error_message = "dev should not keep blob versions."
  }
}

run "prod_settings" {
  command = plan

  variables {
    environment = "prod"
  }

  assert {
    condition     = azurerm_storage_account.this.account_replication_type == "GRS"
    error_message = "prod should use GRS."
  }

  assert {
    condition     = azurerm_storage_account.this.blob_properties[0].versioning_enabled
    error_message = "prod should keep blob versions."
  }
}
