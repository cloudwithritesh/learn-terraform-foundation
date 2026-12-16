# 09 - Git workflow for Terraform

Terraform code in Git: tracking, staging, committing, branching, undoing changes, and a pull request workflow where GitHub Actions plans against Azure and applies after approval.

The demo copies this folder into a new GitHub repository of your own, because a workflow only runs from the root of a repo.

| File | Shows |
|------|-------|
| `main.tf` | a resource group and a VNet, both free |
| `versions.tf` | an `azurerm` backend with the account details left out |
| `.gitignore` | what stays out of Git, and what does not: `.terraform.lock.hcl` is committed |
| `workflow/terraform.yml` | fmt, validate and plan on pull requests, apply on merge to main |

GitHub signs in to Azure with OIDC, so no secret is stored anywhere.

## Setup

**State storage**

```bash
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
SA=sttfstate$RANDOM

az group create -n rg-tfstate -l southeastasia
az storage account create -n $SA -g rg-tfstate -l southeastasia --sku Standard_LRS --allow-blob-public-access false
az role assignment create --assignee $(az ad signed-in-user show --query id -o tsv) \
  --role "Storage Blob Data Contributor" --scope $(az storage account show -n $SA -g rg-tfstate --query id -o tsv)
az storage container create -n tfstate --account-name $SA --auth-mode login
```

The role assignment can take a minute to apply.

**Demo repository**

```bash
gh repo create tf-gitops-demo --private --clone
cd tf-gitops-demo
cp -r <path to>/09-git-workflow/. .
mkdir -p .github/workflows && mv workflow/terraform.yml .github/workflows/ && rmdir workflow
cp backend.hcl.example backend.hcl    # set storage_account_name to $SA
```

**OIDC login for GitHub Actions**

```bash
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
APP_ID=$(az ad app create --display-name gh-tf-gitops-demo --query appId -o tsv)
az ad sp create --id $APP_ID

for subject in pull_request environment:production; do
  az ad app federated-credential create --id $APP_ID --parameters "{
    \"name\": \"$(echo $subject | tr ':' '-')\",
    \"issuer\": \"https://token.actions.githubusercontent.com\",
    \"subject\": \"repo:$REPO:$subject\",
    \"audiences\": [\"api://AzureADTokenExchange\"]
  }"
done

az role assignment create --assignee $APP_ID --role Contributor --scope /subscriptions/$ARM_SUBSCRIPTION_ID
az role assignment create --assignee $APP_ID --role "Storage Blob Data Contributor" \
  --scope $(az storage account show -n $SA -g rg-tfstate --query id -o tsv)

gh variable set AZURE_CLIENT_ID --body $APP_ID
gh variable set AZURE_TENANT_ID --body $(az account show --query tenantId -o tsv)
gh variable set AZURE_SUBSCRIPTION_ID --body $ARM_SUBSCRIPTION_ID
gh variable set TFSTATE_RESOURCE_GROUP --body rg-tfstate
gh variable set TFSTATE_STORAGE_ACCOUNT --body $SA
```

In the repo settings, create an environment called `production` and add yourself as a required reviewer.

## Demo

**1. Track, stage, commit**

```bash
git status                     # everything is untracked
git add .
git status                     # now staged
git commit -m "feat: resource group and vnet"
git push
```

**2. What Git should not see**

```bash
terraform init -backend-config=backend.hcl
git status                     # only .terraform.lock.hcl shows up
git check-ignore -v .terraform backend.hcl
git add .terraform.lock.hcl
git commit -m "chore: provider lock file"
git push
```

The lock file is committed so every run uses the same provider versions. State, plans and `backend.hcl` never are.

**3. Feature branch and pull request**

```bash
git switch -c feature/owner-tag
```

Add `owner = "<your name>"` under `managed_by` in `variables.tf`, without lining up the `=` signs.

```bash
git commit -am "feat: owner tag"
git push -u origin feature/owner-tag
gh pr create --fill
gh pr checks --watch           # fmt fails
terraform fmt
git commit -am "style: fmt"
git push
gh pr checks --watch           # passes, the plan is in the job log
```

That is a speculative plan: it shows the change, nothing is applied.

**4. Look back, and undo**

```bash
git log --oneline
git log -p -1
```

Undo a commit by adding a new one, which is safe on shared and protected branches:

```bash
git revert --no-edit HEAD
git log --oneline
git revert --no-edit HEAD      # undo the undo
```

Rewrite history only on a branch nobody else uses:

```bash
git reset --hard HEAD~1
git log --oneline
git reset --hard origin/feature/owner-tag
```

**5. Merge and promote**

```bash
gh pr merge --squash --delete-branch
git switch main && git pull
gh run watch                   # apply waits for approval on production
```

Approve it in the Actions tab, then:

```bash
az group show -n rg-gitops-demo --query tags
```

**6. Hotfix.** Branch from main, fix, open a pull request, merge. Same pipeline, smaller change:

```bash
git switch -c hotfix/address-space
```

## Clean up

```bash
terraform destroy -auto-approve
gh repo delete tf-gitops-demo --yes
az ad app delete --id $APP_ID
az group delete -n rg-tfstate --yes
```
