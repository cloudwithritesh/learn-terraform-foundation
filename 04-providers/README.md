# 04 - Providers

Requiring providers, source addresses, local names and aliases.

The alias demo uses the AWS provider because its point is two configurations of one provider. It only reads the configured region, so dummy keys are enough and no AWS account is needed. The first `terraform init` downloads the AWS provider (about 180 MB). The `http` demo needs internet.

| File | Shows |
|------|-------|
| `versions.tf` | `required_providers`: source, version, local name |
| `providers.tf` | a default `aws` configuration and an `aws.sydney` alias |
| `main.tf` | resources and data sources picking a provider |

## Setup

```bash
cd 04-providers
export AWS_ACCESS_KEY_ID=demo
export AWS_SECRET_ACCESS_KEY=demo
terraform init
```

## Demo

**1. Where providers come from**

```bash
terraform providers
ls .terraform/providers/registry.terraform.io/hashicorp/
terraform version
```

`hashicorp/aws` is short for `registry.terraform.io/hashicorp/aws`: hostname, namespace, type.

**2. No provider block needed.** `random` has nothing to configure, so `random_pet` works with only `required_providers`.

```bash
terraform apply -auto-approve
terraform output
```

**3. Local names.** `hashicorp/http` is required as `hashicorp-http`, the way you would name it if another `http` provider were also in use. Its data source has to say `provider = hashicorp-http`.

Remove that line and run:

```bash
terraform plan        # Warning: Duplicate required provider
```

Put it back.

**4. Aliases**

```bash
terraform output regions       # ap-southeast-1 and ap-southeast-2
```

Remove `provider = aws.sydney` from `data.aws_region.sydney`:

```bash
terraform plan        # sydney now reads ap-southeast-1 from the default
```

Put it back. Show what happens without credentials:

```bash
unset AWS_SECRET_ACCESS_KEY
terraform plan        # No valid credential sources found
export AWS_SECRET_ACCESS_KEY=demo
```

## Clean up

```bash
terraform destroy -auto-approve
rm -rf .terraform .terraform.lock.hcl terraform.tfstate*
```
