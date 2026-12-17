# 01 - How Terraform works

Uses the `random` and `local` providers, so no cloud account is needed.

## Init

```bash
terraform init
terraform fmt
terraform validate
```

## Plan and apply

```bash
terraform plan
terraform plan -out=demo.tfplan
terraform apply demo.tfplan
cat generated/app-config.json
```

## State

```bash
terraform state list
terraform state show random_pet.app_name
terraform output
terraform show
```

Open `terraform.tfstate` and look at `serial`, `lineage` and `random_pet.app_name`.

Drift:

```bash
rm generated/welcome.txt
terraform plan
terraform apply -auto-approve
```

Change detection:

```bash
terraform plan -var environment=prod
```

## Dependency graph

`dot` comes from Graphviz. Install it first:

```bash
brew install graphviz          # macOS
sudo apt install graphviz      # Ubuntu
winget install graphviz        # Windows
```

```bash
terraform graph
terraform graph | dot -Tpng > graph.png
```

Without Graphviz, `terraform graph` still prints the graph as DOT text.

Comment out `depends_on` in `welcome` and run `terraform graph` again.

## Destroy

```bash
terraform plan -destroy
terraform destroy
```
