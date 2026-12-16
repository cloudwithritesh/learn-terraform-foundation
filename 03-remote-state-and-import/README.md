# 03 - Remote state and import

Lesson 01 covered the state file itself. This one shares state between two configurations, works with the state CLI, imports existing objects and refactors with `moved`. Uses only the `random` and `local` providers, so no cloud account is needed.

| Folder | Shows |
|--------|-------|
| `network/` | the producer: outputs a VNet name, VLAN and subnet |
| `app/` | the consumer: reads those outputs with `terraform_remote_state` |

## Setup

```bash
cd 03-remote-state-and-import/network
terraform init
terraform apply -auto-approve
```

## Demo

**1. Share outputs with terraform_remote_state**

```bash
cd ../app
terraform init
terraform apply -auto-approve
cat generated/app-config.json
```

`app` has no `random` provider. It only reads the root outputs from `../network/terraform.tfstate`.

Change the network and the app follows the latest state:

```bash
cd ../network
terraform apply -auto-approve -replace=random_shuffle.subnet
cd ../app
terraform plan
```

**2. State CLI**

```bash
cd ../network
terraform state list
terraform state show random_integer.vlan
terraform state pull | head -20
```

Rename by hand, then put it back:

```bash
terraform state mv random_shuffle.subnet random_shuffle.subnets
terraform plan      # config and state no longer match: 1 add, 1 destroy
terraform state mv random_shuffle.subnets random_shuffle.subnet
```

Forget a resource and import it back with the CLI:

```bash
terraform state show random_integer.vlan     # note the result, e.g. 993
terraform state rm random_integer.vlan
terraform plan                               # wants to create it again
terraform import random_integer.vlan 993,100,999
terraform plan                               # no changes
```

**3. Locking**

Terminal 1:

```bash
terraform apply -replace=random_pet.vnet      # leave it at the prompt
```

Terminal 2:

```bash
terraform plan                               # Error acquiring the state lock
```

Answer `no` in terminal 1.

**4. Import block and config generation**

Uncomment the block in `import.tf`, then:

```bash
terraform plan -generate-config-out=generated.tf
cat generated.tf
```

Review it: drop the `null` lines and move the resource into `main.tf`. Then:

```bash
rm generated.tf
terraform apply                              # 1 to import, 0 to add
terraform state list
```

Delete the import block once it has been applied.

**5. Moved block**

In `main.tf` rename `random_pet.vnet` to `random_pet.network`, and update `outputs.tf`.

```bash
terraform plan        # destroy vnet, create network
```

Uncomment the block in `moved.tf`:

```bash
terraform plan        # random_pet.vnet has moved to random_pet.network
terraform apply -auto-approve
```

## Clean up

```bash
cd ../app && terraform destroy -auto-approve
cd ../network && terraform destroy -auto-approve
cd .. && rm -rf */.terraform */.terraform.lock.hcl */terraform.tfstate* */generated */generated.tf
```
