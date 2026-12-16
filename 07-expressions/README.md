# 07 - Expressions

Conditionals, `for`, splat, functions, `count`, `for_each`, templates and dynamic blocks. Uses only the `local` and `archive` providers, so no cloud account is needed.

| File | Shows |
|------|-------|
| `locals.tf` | interpolation, conditional, arithmetic, `for`, filtering, functions |
| `main.tf` | `count`, `for_each` over a set and a map, `templatefile`, a dynamic block |
| `outputs.tf` | splat and a `for` over `for_each` resources |

## Setup

```bash
cd 07-expressions
terraform init
terraform apply -auto-approve
```

## Demo

**1. Basic expressions.** Run `terraform console` and type:

```hcl
local.name                      # interpolation
local.replicas                  # conditional
local.capacity                  # arithmetic
5 > 3 && "a" != "b"             # logical
upper("hello ${var.environment}")
```

```bash
echo 'local.replicas' | terraform console -var environment=prod    # 3
```

**2. for expressions**

```hcl
local.upper_apps                # list to list
local.app_ports                 # list to map
local.admin_users               # filter with if
local.regular_users
```

**3. Functions**

```hcl
length(var.apps)
min([55, 2453, 2]...)           # expand a list into arguments
local.highest_port
timestamp()
```

**4. Splat**

```hcl
local_file.by_count[*].filename
values(local_file.by_map)[*].content    # for_each gives a map, so take values() first
```

**5. count vs for_each.** Remove `api` from the middle of the list:

```bash
terraform plan -var 'apps=["web","worker"]'
```

`count` shifts the index: `by_count[1]` is replaced and `by_count[2]` destroyed. `for_each` only destroys `by_set["api"]`.

**6. templatefile**

```bash
cat nginx.conf.tftpl
cat generated/nginx.conf
```

**7. Dynamic block.** One `source` block per app in the zip:

```bash
unzip -l generated/bundle.zip
```

**8. Functions that break the plan.** Add `${timestamp()}` to the content of `by_set`:

```bash
terraform apply -auto-approve
terraform plan        # changes again, every time
```

Take it out.

## Clean up

```bash
terraform destroy -auto-approve
rm -rf .terraform .terraform.lock.hcl terraform.tfstate* generated
```
