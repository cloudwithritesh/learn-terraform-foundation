# 02 · Variables, locals and outputs

How to pass values into a configuration, compute values inside it, and get values back out. Uses only the `local` provider, so no cloud account is needed.

| File | Shows |
|------|-------|
| `variables.tf` | types, validation, a required variable, a sensitive variable |
| `locals.tf` | `name_prefix`, a conditional, `merge()` for tags |
| `main.tf` | resources that read the variables (count from a number and a bool) |
| `outputs.tf` | string, list, map and sensitive outputs |
| `terraform.tfvars` | values loaded automatically |
| `prod.tfvars` | values loaded only with `-var-file` |

## Setup

```bash
cd 02-variables-locals-outputs
export TF_VAR_api_token=demo-token-123
terraform init
terraform apply
cat generated/webapp-dev-config.json
```

## Demo

**1. Types and validation**

```bash
terraform plan -var replica_count=abc    # not a number
terraform plan -var replica_count=9      # fails validation
terraform plan -var environment=qa       # fails validation
```

**2. Required variable.** Comment out `owner` in `terraform.tfvars`, run `terraform plan`, and Terraform asks for it. Put it back.

**3. Number and bool drive count**

```bash
terraform plan -var replica_count=4 -var create_readme=false
```

Two replicas to add, the README to destroy.

**4. Precedence.** Last one wins: default, `TF_VAR_`, `terraform.tfvars`, `*.auto.tfvars`, `-var-file`, `-var`.

```bash
echo 'var.environment' | terraform console                                          # "dev"
echo 'var.environment' | TF_VAR_environment=staging terraform console                # "staging"
echo 'var.environment' | terraform console -var-file=prod.tfvars                     # "prod"
echo 'var.environment' | terraform console -var-file=prod.tfvars -var environment=dev   # "dev"
```

Uncomment `environment` in `terraform.tfvars` to show it beating `TF_VAR_environment`.

**5. Locals.** Prod forces HTTPS on even though `prod.tfvars` says false:

```bash
echo 'local.https_enabled' | terraform console -var-file=prod.tfvars   # true
terraform plan -var-file=prod.tfvars
```

**6. Outputs**

```bash
terraform output
terraform output -raw name_prefix
terraform output -json
terraform output api_token
```

`api_token` shows as `<sensitive>` until you ask for it by name.

**7. Sensitive values**

- The plan shows `(sensitive value)` for the token.
- Remove `sensitive = true` from the `api_token` output and run `terraform plan`: Terraform refuses.
- `grep demo-token terraform.tfstate`: sensitive values are still plain text in state.

## Clean up

```bash
terraform destroy -auto-approve
rm -rf .terraform .terraform.lock.hcl terraform.tfstate* generated
```
