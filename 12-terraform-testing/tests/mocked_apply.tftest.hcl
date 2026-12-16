mock_provider "azurerm" {
  source = "./tests/mocks"

  override_data {
    target = data.azurerm_client_config.current
    values = {
      object_id = "11111111-1111-1111-1111-111111111111"
    }
  }
}

variables {
  name_prefix = "demo"
}

run "apply_with_mocks" {
  assert {
    condition     = output.blob_endpoint == "https://mock.blob.core.windows.net/"
    error_message = "Unexpected endpoint ${output.blob_endpoint}."
  }

  assert {
    condition     = azurerm_storage_account.this.tags.deployed_by == "11111111-1111-1111-1111-111111111111"
    error_message = "deployed_by tag should come from azurerm_client_config."
  }
}

run "http_endpoint_fails" {
  state_key = "http"

  override_resource {
    target = azurerm_storage_account.this
    values = {
      primary_blob_endpoint = "http://mock.blob.core.windows.net/"
    }
  }

  expect_failures = [azurerm_storage_account.this]
}
