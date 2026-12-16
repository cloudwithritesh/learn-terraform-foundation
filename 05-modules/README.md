# 05 - Modules

A local child module called more than once from the root module. Uses only the `random` and `local` providers, so no cloud account is needed.

```
05-modules/
├── main.tf          root module: calls modules/app twice
├── outputs.tf
├── versions.tf
└── modules/app/     child module
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    └── versions.tf  minimum provider versions only
```

## Setup

```bash
cd 05-modules
terraform init
cat .terraform/modules/modules.json
```

## Demo

**1. One module, two calls**

```bash
terraform apply -auto-approve
ls generated
terraform state list
```

Every module resource is addressed as `module.<name>.<resource>`.

**2. Inputs.** `web` uses the default `replicas`, `api` sets `replicas = 2`. Try a missing required input: remove `name` from `module "web"`.

```bash
terraform plan        # The argument "name" is required
```

Put it back.

**3. Outputs.** The root only sees what the module outputs.

```bash
terraform output
echo 'module.web.endpoint' | terraform console
echo 'module.web.full_name' | terraform console    # Unsupported attribute: it is a local, not an output
```

`local_file.inventory` in the root reads `module.web.endpoint` and `module.api.endpoint`.

**4. Change the module, every caller changes.** Add `replicas = var.replicas` to the JSON in `modules/app/main.tf`:

```bash
terraform plan        # both web.json and api.json are replaced
```

**5. count on a module.** Uncomment `module "worker"` in `main.tf`:

```bash
terraform plan        # Error: Module not installed
terraform get
terraform plan        # module.worker[0], [1], [2]
terraform apply -auto-approve
```

**6. Other sources.** Only `source` changes:

```hcl
source = "./modules/app"                                  # local path
source = "Azure/avm-res-resources-resourcegroup/azurerm"  # registry, add version = "..."
source = "github.com/<org>/<repo>//modules/app"           # git
```

## Clean up

```bash
terraform destroy -auto-approve
rm -rf .terraform .terraform.lock.hcl terraform.tfstate* generated
```
