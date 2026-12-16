# 04 - Providers

Requiring providers, source addresses, local names and aliases.

The alias demo uses `azurerm` and needs a real subscription: `terraform plan` signs in to Azure. It creates two empty resource groups, which cost nothing. The `http` demo needs internet.

| File | Shows |
|------|-------|
| `versions.tf` | `required_providers`: source, version, local name |
| `providers.tf` | a default `azurerm` configuration and an `azurerm.dr` alias |
| `main.tf` | resources and data sources picking a provider |

## Setup

```bash
cd 04-providers
az login
export TF_VAR_subscription_id=$(az account show --query id -o tsv)
export TF_VAR_dr_subscription_id=<second subscription id>    # optional, defaults to the first
terraform init
```

## Demo

**1. Where providers come from**

```bash
terraform providers
ls .terraform/providers/registry.terraform.io/hashicorp/
terraform version
```

`hashicorp/azurerm` is short for `registry.terraform.io/hashicorp/azurerm`: hostname, namespace, type.

**2. Provider configuration.** `random` has nothing to configure, so `random_pet` works with only `required_providers`. `azurerm` does: comment out `features {}` in the first block.

```bash
terraform validate    # The argument "features" is required
```

Put it back.

**3. Local names.** `hashicorp/http` is required as `hashicorp-http`, the way you would name it if another `http` provider were also in use. Its data source has to say `provider = hashicorp-http`.

Remove that line and run:

```bash
terraform validate    # Warning: Duplicate required provider
```

Put it back.

**4. Aliases**

```bash
terraform apply -auto-approve
terraform output resource_groups
terraform state pull | grep '"provider"'
```

`primary` uses the default configuration and `dr` uses `azurerm.dr`. With a second subscription set, the two IDs show different subscriptions.

## Clean up

```bash
terraform destroy -auto-approve
rm -rf .terraform .terraform.lock.hcl terraform.tfstate*
```
