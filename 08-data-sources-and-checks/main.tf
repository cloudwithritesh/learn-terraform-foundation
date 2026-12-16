# Demo 1: read a file Terraform does not manage
data "local_file" "team" {
  filename = "${path.module}/team.json"

  lifecycle {
    postcondition {
      condition     = can(jsondecode(self.content).owner)
      error_message = "team.json must have an owner."
    }
  }
}

locals {
  team = jsondecode(data.local_file.team.content)
}

resource "local_file" "roster" {
  filename = "${path.module}/generated/roster.txt"
  content  = "${local.team.team} (${local.team.owner})\n${join("\n", local.team.members)}\n"

  lifecycle {
    precondition {
      condition     = length(local.team.members) >= var.min_members
      error_message = "The team needs at least ${var.min_members} members."
    }
  }
}

# Demo 2: depends on a managed resource, so it is read during apply
data "local_file" "roster" {
  filename = local_file.roster.filename
}

# Demo 3: check block, a failed assert is only a warning
check "terraform_cloud" {
  data "http" "status" {
    url = var.health_url
  }

  assert {
    condition     = data.http.status.status_code == 200
    error_message = "${var.health_url} returned ${data.http.status.status_code}"
  }
}
