# =============================================================================
# versions.tf : WHICH Terraform and WHICH providers this config needs
# =============================================================================
# Terraform core knows nothing about clouds or files. Every resource comes from
# a PROVIDER plugin. `terraform init` reads this block, downloads the plugins
# into .terraform/ and pins exact versions in .terraform.lock.hcl.
#
# This lesson uses providers that need NO cloud account, so the demo runs on
# any laptop, offline after init, with zero cost:
#   - hashicorp/random : generates names and numbers (lives only in state)
#   - hashicorp/local  : creates real files on your disk (you can SEE them)
# =============================================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}
