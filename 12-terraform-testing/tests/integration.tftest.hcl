run "setup" {
  module {
    source = "./tests/setup"
  }
}

run "create_storage" {
  variables {
    name_prefix = "itest"
    suffix      = run.setup.suffix
  }

  assert {
    condition     = startswith(output.blob_endpoint, "https://stitestdev${run.setup.suffix}.blob.core.windows.net")
    error_message = "Unexpected endpoint ${output.blob_endpoint}."
  }

  assert {
    condition     = azurerm_storage_container.data.name == "data"
    error_message = "data container missing."
  }
}
