# 06 - Versioning and the lock file

Version constraints on Terraform and providers, and the dependency lock file. Uses only the `random` provider, so no cloud account is needed.

`.terraform.lock.hcl` is not ignored in this folder: it belongs in version control.

## Setup

```bash
cd 06-versioning-and-lock-file
terraform init
cat .terraform.lock.hcl
git add .terraform.lock.hcl
```

The lock file records the version picked, the constraints it satisfied and the package hashes. Staging it lets `git diff` show what changes later.

## Demo

**1. Terraform version.** In `versions.tf` set `required_version = "= 1.0.0"`:

```bash
terraform init        # Unsupported Terraform Core version
```

Put it back to `>= 1.5.0`.

**2. The lock file wins.** Set the `random` version to `"= 3.6.3"`:

```bash
terraform init            # locked 3.x does not match: must use -upgrade
terraform init -upgrade
cat .terraform.lock.hcl   # version 3.6.3
git diff .terraform.lock.hcl
```

**3. Operators.** Change the `random` version, run `terraform init -upgrade` each time and read the version it installs:

```hcl
version = "= 3.6.3"                       # exactly this one
version = "~> 3.6.0"                      # newest 3.6.x
version = "~> 3.6"                        # newest 3.x
version = ">= 3.5.0, != 3.6.3, < 4.0.0"   # a range with one version excluded
```

**4. Root and child must agree.** `child/versions.tf` sets a minimum of `>= 3.5`. Set the root to `"= 3.6.3"` and the child to `">= 3.7"`:

```bash
terraform init -upgrade   # no available releases match the given constraints
terraform providers       # constraints from the root and the child
```

Put the child back to `>= 3.5` and the root to `~> 3.6`.

**5. Hashes for every platform** the team uses:

```bash
terraform providers lock -platform=linux_amd64 -platform=darwin_arm64 -platform=windows_amd64
cat .terraform.lock.hcl
```

## Clean up

```bash
terraform destroy -auto-approve
git rm -q --cached .terraform.lock.hcl
rm -rf .terraform .terraform.lock.hcl terraform.tfstate*
```
