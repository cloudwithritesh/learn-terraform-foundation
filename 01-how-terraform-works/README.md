# 01 · How Terraform works

The first lesson: what Terraform does when you run `init`, `plan`, `apply` and `destroy`, what the state file is, and how Terraform decides the order to build things in.

**No cloud account needed.** The demo uses the `random` and `local` providers, so it runs on any laptop, costs nothing and finishes in seconds. Every "resource" is either a value in state (`random_*`) or a real file you can open (`local_file`). The same workflow applies to Azure, AWS or GCP in later lessons.

## What's in this folder

| File | What it shows |
|------|---------------|
| `versions.tf` | Terraform version and provider requirements |
| `variables.tf` | Inputs you change during the demo |
| `main.tf` | 5 resources, labelled DEMO 1 to 4: no dependency, implicit dependency, `depends_on`, and an optional `count` block to uncomment |
| `outputs.tf` | Values printed after apply and read back from state |

What `main.tf` builds:

```
random_pet.app_name ─┐
                     ├──> local_file.app_config ──┐ (depends_on)
random_integer.port ─┘                            ├──> local_file.welcome
random_id.build ──────────────────────────────────┘ (reference)
```

## Before you start

- Terraform 1.5 or newer (`terraform version`)
- Optional, for the graph picture: Graphviz (`dot -V`)
- Internet for `terraform init` only

```bash
cd 01-how-terraform-works
```

## Demo walkthrough

### 1. The workflow: write → init → plan → apply

```bash
terraform init
```

Point out:
- `.terraform/` now holds the provider plugins it downloaded.
- `.terraform.lock.hcl` pins the exact provider versions, so the whole team gets the same ones.
- Terraform core itself manages nothing. Providers do the real work.

```bash
terraform fmt
terraform validate
```

Point out: `fmt` fixes style, `validate` checks syntax and references. Neither talks to any real system.

### 2. Plan: what Terraform *would* do

```bash
terraform plan
```

Point out:
- `Plan: 5 to add, 0 to change, 0 to destroy.`
- `(known after apply)`: some values only exist once the resource is created.
- Nothing has been created yet. Run `ls` to prove there is no `generated/` folder and no state file.
- The plan symbols: `+` create, `~` update in place, `-/+` destroy and re-create, `-` destroy.

Save a plan so apply does exactly what was reviewed:

```bash
terraform plan -out=demo.tfplan
```

### 3. Apply: make it real

```bash
terraform apply demo.tfplan
```

Point out:
- The creation order in the log: the three `random_*` resources go first (in parallel), then `app_config`, then `welcome`.
- The outputs at the end.
- The real files:

```bash
cat generated/app-config.json
cat generated/WELCOME.txt
```

Run `terraform apply` without a saved plan once to show the interactive `yes` prompt.

### 4. The state file: Terraform's memory

```bash
ls                                   # terraform.tfstate has appeared
terraform state list                 # every resource Terraform manages
terraform state show random_pet.app_name
terraform output                     # read straight from state, no apply needed
terraform show                       # the whole state, human-readable
```

Open `terraform.tfstate` in an editor and point out:
- It's JSON: `version`, `serial` (goes up on every change), `lineage` (unique ID of this state).
- `random_pet.app_name` exists **only** here. No file, no cloud. Lose the state and Terraform forgets it.
- It stores every attribute in plain text, which is why state never goes in Git (see `.gitignore`) and why teams use remote state with locking (a later lesson).

**No-change plan.** Run `terraform plan` again. Terraform compares config, state and the real world, finds nothing different and says `No changes`. That is idempotency.

**Drift.** Delete a file behind Terraform's back, then plan:

```bash
rm generated/WELCOME.txt
terraform plan        # local_file.welcome will be created
terraform apply -auto-approve
```

Point out: Terraform refreshes state against reality first, notices the file is gone and puts it back. This is the "desired state" model.

### 5. Change detection

```bash
terraform plan -var environment=prod
```

Point out:
- Only the resources that use `var.environment` change. `random_integer.port` and `random_id.build` are untouched.
- `random_pet.app_name must be replaced` because of `keepers` (see `main.tf`).
- The two files show `-/+` because the `local` provider can't edit a file in place, so a content change means replace. Other providers update many attributes in place (`~`).
- The replacement ripples: a new pet name means new config content.

Apply it if you want to show the replacement happen, or skip.

### 6. The resource dependency graph

```bash
terraform graph
```

Point out the edges in the output, for example `"local_file.app_config" -> "random_pet.app_name"`. Read the arrow as "depends on".

With Graphviz installed, draw it:

```bash
terraform graph | dot -Tpng > graph.png
```

No Graphviz? Paste the `terraform graph` output into any online Graphviz viewer.

Then show the two kinds of dependency:
- **Implicit (DEMO 2).** `app_config` references the pet and the port, so Terraform orders them itself. You never write the order.
- **Explicit (DEMO 3).** `welcome` has `depends_on = [local_file.app_config]`. Comment that line out, run `terraform graph` again, and the `welcome -> app_config` edge disappears. Use `depends_on` only when there is a hidden dependency Terraform can't see from references.

### 7. Optional: count (DEMO 4)

Uncomment the `local_file.notes` block at the bottom of `main.tf`, then:

```bash
terraform plan
```

Point out the three addresses `local_file.notes[0]`, `[1]`, `[2]` from one block. Comment it out again before you destroy, or leave it in and destroy everything together.

### 8. Destroy: clean up

```bash
terraform plan -destroy     # preview first
terraform destroy
```

Point out:
- Destroy runs in **reverse** dependency order: `welcome` first, then `app_config`, and the pet and port last. Compare it with the creation order from step 3.
- `terraform state list` now prints nothing, and the files are gone.
- `terraform.tfstate` still exists but is empty of resources, and `terraform.tfstate.backup` holds the previous version.

## Key takeaways

1. You describe the **desired end state** in `.tf` files. Terraform works out the steps.
2. `init` downloads providers, `plan` previews, `apply` makes it real, `destroy` removes it.
3. The **state file** maps your config to real resources. Protect it and never commit it.
4. Terraform builds a **dependency graph** from references, runs independent resources in parallel, and destroys in reverse order.
5. Re-running with no changes does nothing. Running after drift fixes the drift.

## Reset between sessions

```bash
terraform destroy -auto-approve
rm -rf .terraform terraform.tfstate* .terraform.lock.hcl demo.tfplan generated graph.png
```
