# 12 - Terraform testing

Testing a configuration with `terraform test`: plan-only unit tests, failure tests, mocked providers and one integration test that builds real resources on Azure.

The configuration is a resource group and a storage account whose settings change with `environment`: LRS for dev and test, GRS with blob versioning for prod.

```
12-terraform-testing/
├── main.tf, variables.tf, outputs.tf, versions.tf
└── tests/
    ├── unit.tftest.hcl           plan only, mocked provider
    ├── validation.tftest.hcl     expect_failures on input variables
    ├── mocked_apply.tftest.hcl   apply with mocks, override_data, override_resource
    ├── integration.tftest.hcl    real apply and destroy on Azure
    ├── mocks/azurerm.tfmock.hcl  mock values shared by the test files
    └── setup/                    helper module for the integration test
```

Only the integration test needs Azure. The rest run anywhere, with no sign-in.

## Setup

```bash
cd 12-terraform-testing
terraform init
```

## Demo

**1. Unit tests**

```bash
terraform test -filter=tests/unit.tftest.hcl
```

`command = plan` checks values Terraform knows before anything is created. `variables` at the top apply to every run, and a run can override them, as `prod_settings` does.

Break it: change `"GRS"` to `"LRS"` in `main.tf` and run again. Put it back.

**2. Expecting failure**

```bash
terraform test -filter=tests/validation.tftest.hcl
```

`unknown_environment` passes because `var.environment` fails its validation. Remove the `validation` block from `environment` in `variables.tf`, run again, and that test fails with `Missing expected failure`. Put it back.

**3. Mocks**

```bash
terraform test -filter=tests/mocked_apply.tftest.hcl
```

`mock_provider "azurerm"` stands in for Azure, so the apply runs with no sign-in and creates nothing. Two things to notice:

- `azurerm` checks the format of IDs, so random mock IDs fail. `tests/mocks/azurerm.tfmock.hcl` gives each resource a realistic one and is shared by every test file.
- `override_data` fixes the identity from `azurerm_client_config`. `override_resource` in `http_endpoint_fails` returns an `http://` endpoint, so the postcondition fails, which is what that run expects. It uses its own `state_key` so it starts from empty state.

**4. Integration test.** This one creates a real storage account and destroys it at the end.

```bash
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
terraform test -filter=tests/integration.tftest.hcl
```

`run "setup"` runs the helper module in `tests/setup` to get a random suffix, and the next run reads it as `run.setup.suffix`.

**5. Everything**

```bash
terraform test
terraform test -verbose -filter=tests/unit.tftest.hcl
```

Without an Azure sign-in, the integration test is the only one that fails.

## Clean up

`terraform test` destroys what it creates. To remove local files:

```bash
rm -rf .terraform .terraform.lock.hcl
```
