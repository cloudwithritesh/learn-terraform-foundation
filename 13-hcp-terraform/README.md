# 13 - HCP Terraform

Running Terraform in HCP Terraform: the `cloud` block, workspaces in a project, remote state and runs, variable sets and their precedence, and a VCS-driven workspace that plans on pull requests. Azure credentials come from dynamic provider credentials, so no secret is stored in HCP Terraform either. That is also why the provider block sets `use_cli = false`: runs never use an `az login`.

| Folder | Does |
|--------|------|
| `.` | the configuration HCP Terraform runs: a resource group and a VNet on Azure |
| `workspace-setup/` | creates the project, a `dev` and a `prod` workspace, and two variable sets with the `tfe` provider |

You need an HCP Terraform organization. The free tier covers everything here.

## Setup

**1. Sign in**

```bash
terraform login
export TF_CLOUD_ORGANIZATION=<your organization>
```

**2. Let HCP Terraform sign in to Azure**

```bash
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
APP_ID=$(az ad app create --display-name hcp-terraform-learn --query appId -o tsv)
az ad sp create --id $APP_ID
az role assignment create --assignee $APP_ID --role Contributor --scope /subscriptions/$ARM_SUBSCRIPTION_ID

for ws in learn-hcp-dev learn-hcp-prod; do
  for phase in plan apply; do
    az ad app federated-credential create --id $APP_ID --parameters "{
      \"name\": \"$ws-$phase\",
      \"issuer\": \"https://app.terraform.io\",
      \"subject\": \"organization:$TF_CLOUD_ORGANIZATION:project:learn-terraform:workspace:$ws:run_phase:$phase\",
      \"audiences\": [\"api://AzureADTokenExchange\"]
    }"
  done
done
```

**3. Create the workspaces**

```bash
cd 13-hcp-terraform/workspace-setup
terraform init
terraform apply \
  -var organization=$TF_CLOUD_ORGANIZATION \
  -var azure_client_id=$APP_ID \
  -var azure_subscription_id=$ARM_SUBSCRIPTION_ID \
  -var azure_tenant_id=$(az account show --query tenantId -o tsv)
cd ..
```

This setup keeps local state. It is a small admin config you run once.

## Demo

**1. The cloud block picks the workspaces.** `versions.tf` has no organization in it: Terraform reads `TF_CLOUD_ORGANIZATION`. Any workspace in the `learn-terraform` project tagged `course = terraform-foundations` belongs to this config.

```bash
terraform init                         # choose learn-hcp-dev
terraform workspace list
terraform workspace select learn-hcp-dev
```

**2. A CLI-driven run**

```bash
terraform plan
terraform apply
```

The plan runs in HCP Terraform and streams back. Open the link it prints: the run is in the workspace's run list.

```bash
ls                                     # no terraform.tfstate
terraform state list
```

State lives in HCP Terraform, versioned, encrypted and locked during runs. See the workspace's States tab.

**3. Variable precedence.** `owner` is set in four places. Watch the `owner` output after each step:

```bash
terraform plan                         # from-global-variable-set: beats terraform.tfvars and the default
```

In the UI, add a Terraform variable `owner = from-workspace` to `learn-hcp-dev`:

```bash
terraform plan                         # from-workspace
TF_VAR_owner=from-shell terraform plan # from-shell
terraform plan -var owner=from-cli     # from-cli
```

In Settings > Variable sets, edit `course-defaults` and tick Prioritize the variable values:

```bash
terraform plan -var owner=from-cli     # from-global-variable-set: a priority set beats everything
```

Untick it. Local `TF_VAR_` and `-var` only reach CLI-driven runs. A VCS-driven run never sees your shell.

**4. VCS-driven runs.** Connect GitHub to your organization in Settings > Version Control and copy the OAuth token ID (`ot-...`). Then make `prod` follow your copy of this repo:

```bash
cd workspace-setup
terraform apply \
  -var organization=$TF_CLOUD_ORGANIZATION \
  -var azure_client_id=$APP_ID \
  -var azure_subscription_id=$ARM_SUBSCRIPTION_ID \
  -var azure_tenant_id=$(az account show --query tenantId -o tsv) \
  -var github_repo=<owner>/<repo> \
  -var oauth_token_id=<ot-...>
cd ..
```

Change `address_space` in `main.tf` on a branch and open a pull request. HCP Terraform posts a speculative plan as a check on the pull request. Merge it and a run starts on `learn-hcp-prod`. Confirm the apply in the UI.

From the CLI, `prod` now only takes plans:

```bash
terraform workspace select learn-hcp-prod
terraform plan                         # speculative plan, allowed
terraform apply                        # refused: the workspace is connected to VCS
```

**5. In the UI**

- Settings > Teams: who can plan, apply or administer each project
- Registry: private modules and providers for the organization
- Settings > Run tasks: outside checks, such as cost or security scans, before or after plan and apply
- Workspace > Health: drift detection, where your plan includes it

## Clean up

```bash
terraform workspace select learn-hcp-dev && terraform destroy
```

`learn-hcp-prod` is VCS-driven, so destroy it in the UI: Settings > Destruction and Deletion > Queue destroy plan. Then:

```bash
cd workspace-setup && terraform destroy -var organization=$TF_CLOUD_ORGANIZATION \
  -var azure_client_id=x -var azure_subscription_id=x -var azure_tenant_id=x
rm -rf .terraform .terraform.lock.hcl terraform.tfstate*
cd .. && rm -rf .terraform .terraform.lock.hcl
az ad app delete --id $APP_ID
```
