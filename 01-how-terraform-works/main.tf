# =============================================================================
# main.tf : the RESOURCES Terraform manages
# =============================================================================
# Dependency graph built in this file (run `terraform graph` to see it):
#
#   random_pet.app_name ─┐
#                        ├──> local_file.app_config ──┐ (explicit depends_on)
#   random_integer.port ─┘                            ├──> local_file.welcome
#   random_id.build ──────────────────────────────────┘ (implicit reference)
#
# The three random_* resources have no dependencies, so Terraform creates
# them in parallel. The files wait for what they need.
# =============================================================================


# -----------------------------------------------------------------------------
# DEMO 1: A resource with NO dependencies
# -----------------------------------------------------------------------------
# random_pet makes a name like "sunny-walrus". It exists ONLY in the state
# file, which makes it perfect for showing "the state file is the memory".
resource "random_pet" "app_name" {
  length    = 2
  separator = "-"

  # `keepers`: when this value changes, the resource is REPLACED (-/+),
  # not updated in place. Try: terraform plan -var environment=prod
  keepers = {
    environment = var.environment
  }
}

resource "random_integer" "port" {
  min = 8000
  max = 8999
}

resource "random_id" "build" {
  byte_length = 4
}


# -----------------------------------------------------------------------------
# DEMO 2: IMPLICIT dependency (Terraform works out the order by itself)
# -----------------------------------------------------------------------------
# This file references random_pet.app_name and random_integer.port, so
# Terraform MUST create those two first. You never write the order yourself.
resource "local_file" "app_config" {
  filename        = "${path.module}/${var.output_dir}/app-config.json"
  file_permission = "0644"

  content = jsonencode({
    app_name    = random_pet.app_name.id
    port        = random_integer.port.result
    environment = var.environment
  })
}


# -----------------------------------------------------------------------------
# DEMO 3: EXPLICIT dependency with depends_on
# -----------------------------------------------------------------------------
# This file does not reference app_config at all, so Terraform could create
# both at the same time. depends_on forces "config first, welcome after".
# Comment out depends_on, run `terraform graph` again, and the edge is gone.
resource "local_file" "welcome" {
  filename        = "${path.module}/${var.output_dir}/WELCOME.txt"
  file_permission = "0644"

  content = <<-TEXT
    Welcome, ${var.team} team!
    This ${var.environment} environment was built by Terraform.
    Build id: ${random_id.build.hex}
  TEXT

  depends_on = [local_file.app_config]
}


# -----------------------------------------------------------------------------
# DEMO 4 (optional): count. One block, many resources.
# -----------------------------------------------------------------------------
# Uncomment, run plan, and show three new addresses:
#   local_file.notes[0], local_file.notes[1], local_file.notes[2]
#
# resource "local_file" "notes" {
#   count    = 3
#   filename = "${path.module}/${var.output_dir}/note-${count.index}.txt"
#   content  = "Note number ${count.index} for ${random_pet.app_name.id}"
# }
