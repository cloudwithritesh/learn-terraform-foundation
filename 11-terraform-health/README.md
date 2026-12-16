# 11 - Terraform health

Keeping a configuration healthy: a standard file layout, variables that explain themselves, credentials kept out of code, and drift caught and handled. Creates a resource group and a VNet on Azure, both free.

| File | Holds |
|------|-------|
| `terraform.tf` | the `terraform` block: required version, providers, backend |
| `main.tf` | provider, locals, resources |
| `variables.tf` | every variable with a type, description, default and validation, in alphabetical order |
| `outputs.tf` | every output, in alphabetical order |

## Setup

```bash
cd 11-terraform-health
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
terraform init
```

## Demo

**1. Credentials stay out of code.** Look at the provider block in `main.tf`: only `features {}`. Terraform finds who you are from the environment.

```bash
env | grep ARM_
az account show --query user
```

A pipeline sets `ARM_CLIENT_ID`, `ARM_TENANT_ID` and `ARM_USE_OIDC=true` instead of using `az login`, as in lesson 09. A service principal secret, if you must use one, goes in `ARM_CLIENT_SECRET`, never in a `.tf` or `.tfvars` file.

**2. Variables that guard themselves**

```bash
terraform plan -var location=westus           # Only southeastasia and eastasia are approved
terraform plan -var environment=qa            # environment must be dev, test or prod
terraform plan -var name=My_App               # name must be 3 to 20 lowercase...
terraform plan -var address_space=10.30.0.0   # address_space must be a CIDR range
```

Every variable has a default, so the plain `terraform plan` needs no input.

**3. Manual or automatic approval**

```bash
terraform plan -out=demo.tfplan   # someone reviews this
terraform apply demo.tfplan       # applies exactly what was reviewed, no prompt
```

`terraform apply -auto-approve` skips the review, which is what a pipeline does after tests have passed.

**4. Drift.** Change the resource group outside Terraform, as someone fixing things in the portal would:

```bash
az group update -n rg-health-dev --set tags.environment=prod
terraform plan
```

The plan opens with `Objects have changed outside of Terraform`, then proposes to set `environment` back to `dev`. The code wins.

To accept what is out there into state without changing Azure:

```bash
terraform plan -refresh-only
terraform apply -refresh-only -auto-approve
terraform output tags          # state now says prod
terraform plan                 # the code still says dev, so it still wants to change it
terraform apply -auto-approve  # back to dev
```

**5. Drift you choose to ignore.** Another team tags for cost:

```bash
az group update -n rg-health-dev --set tags.costcenter=cc-1234
terraform plan                 # wants to remove costcenter
```

Uncomment the `lifecycle` block on the resource group:

```bash
terraform plan                 # No changes
```

**6. Something deleted by hand**

```bash
az network vnet delete -g rg-health-dev -n vnet-health-dev
terraform plan                 # 1 to add
terraform apply -auto-approve
```

HCP Terraform runs this kind of check on a schedule with health assessments, covered in lesson 13.

## Clean up

```bash
terraform destroy -auto-approve
rm -rf .terraform .terraform.lock.hcl terraform.tfstate* demo.tfplan
```
