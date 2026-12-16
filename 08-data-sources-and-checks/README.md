# 08 - Data sources and checks

Reading things Terraform does not manage, and validating them with preconditions, postconditions and check blocks. Uses only the `local` and `http` providers, so no cloud account is needed. The check block calls `https://app.terraform.io`, so it needs internet.

`team.json` stands in for something another team owns. Terraform reads it but never writes it.

| Block | On failure |
|-------|-----------|
| `precondition` on `local_file.roster` | error, run stops |
| `postcondition` on `data.local_file.team` | error, run stops |
| `check "terraform_cloud"` | warning, run continues |

## Setup

```bash
cd 08-data-sources-and-checks
terraform init
```

## Demo

**1. Read during plan, or during apply**

```bash
terraform plan
```

`data.local_file.team` is read straight away. `data.local_file.roster` depends on `local_file.roster`, which does not exist yet, so it shows `read during apply`.

```bash
terraform apply -auto-approve
terraform output roster
```

**2. Someone else changes the source.** Add `"dave"` to `members` in `team.json`:

```bash
terraform plan        # roster.txt is replaced with dave in it
```

**3. Precondition**

```bash
terraform plan -var min_members=5     # Resource precondition failed
```

**4. Postcondition.** Remove `owner` from `team.json`:

```bash
terraform plan        # Resource postcondition failed
```

Put it back.

**5. Check block**

```bash
terraform plan -var health_url=https://releases.hashicorp.com/does-not-exist   # returned 404
terraform plan -var health_url=https://does-not-exist.invalid                  # request error
```

Both come back as warnings, and the plan still finishes. `data.http.status` lives inside the check, so nothing outside it can reference it.

## Clean up

```bash
terraform destroy -auto-approve
rm -rf .terraform .terraform.lock.hcl terraform.tfstate* generated
```
