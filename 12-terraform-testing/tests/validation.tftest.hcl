mock_provider "azurerm" {
  source = "./tests/mocks"
}

variables {
  name_prefix = "demo"
}

run "valid_inputs" {
  command = plan
}

run "unknown_environment" {
  command = plan

  variables {
    environment = "qa"
  }

  expect_failures = [var.environment]
}

run "prefix_too_long" {
  command = plan

  variables {
    name_prefix = "waytoolongprefix"
  }

  expect_failures = [var.name_prefix]
}
