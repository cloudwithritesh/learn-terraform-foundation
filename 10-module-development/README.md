# 10 - Module development

Writing modules that describe an architecture, not one resource. Two building-block modules are composed side by side in a flat root, a data-only module stands in for one of them, and conditions record what each module assumes and guarantees.

```
10-module-development/
├── main.tf                  root: a flat composition of two modules
├── moved.tf                 refactoring demo
├── consumer/                a second root that joins the existing network
└── modules/
    ├── network/             VNet, subnets, NSG and associations
    ├── private-storage/     storage account locked to chosen subnets, plus containers
    └── join-network/        data-only: reads an existing network, same outputs as network/
```

Everything here is free or close to it: a VNet, an NSG and two LRS storage accounts.

## Setup

```bash
cd 10-module-development
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
terraform init
```

From this lesson on, the subscription comes from `ARM_SUBSCRIPTION_ID`, which `azurerm` reads directly, so there is no `subscription_id` variable.

## Demo

**1. Composition**

```bash
terraform apply -auto-approve
terraform state list
terraform output
```

The root wires the modules together. `private-storage` never looks up a subnet itself: it gets `module.network.subnets["app"]` passed in. That is dependency inversion.

Neither module is a thin wrapper. `network` is four resource types, `private-storage` is an account, its network rules and its containers.

**2. Assumptions and guarantees.** `private-storage` assumes every allowed subnet has the `Microsoft.Storage` service endpoint, and guarantees the account is closed to the internet. Allow the `data` subnet as well:

```hcl
allowed_subnets = [module.network.subnets["app"], module.network.subnets["data"]]
```

```bash
terraform plan        # Resource precondition failed
```

Put it back. A typo in a subnet prefix is caught the same way in `network`: try `prefix = "10.20.1.5/24"`.

**3. Create it, or bring it.** The modules take a resource group as an object with `name` and `location`. Swap the managed one for an existing one:

```bash
az group create -n rg-existing -l southeastasia
```

Uncomment the data source in `main.tf`, set `resource_group = data.azurerm_resource_group.this` in `locals`, and comment out the resource.

```bash
terraform plan        # everything moves to rg-existing
```

Put it back without applying.

**4. Data-only module.** `consumer/` adds a second storage account to the network you already have. It reads the network with `join-network`, which has the same outputs as `network`, so `private-storage` cannot tell the difference.

```bash
cd consumer
terraform init
terraform apply -auto-approve
cd ..
```

**5. Module sources stay flat.** Modules call no other modules. The root decides how they fit together.

```bash
cat .terraform/modules/modules.json
```

**6. Refactor with moved.** Rename `module "storage"` to `module "app_storage"` in `main.tf` and in `outputs.tf`:

```bash
terraform plan        # destroys and recreates the storage account
```

Uncomment the block in `moved.tf`:

```bash
terraform plan        # module.storage has moved to module.app_storage, 0 to change
terraform apply -auto-approve
```

## Clean up

```bash
cd consumer && terraform destroy -auto-approve && cd ..
terraform destroy -auto-approve
az group delete -n rg-existing --yes
rm -rf .terraform .terraform.lock.hcl terraform.tfstate* consumer/.terraform consumer/.terraform.lock.hcl consumer/terraform.tfstate*
```
