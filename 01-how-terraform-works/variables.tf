# =============================================================================
# variables.tf : INPUTS. Change these to show how a plan reacts to change.
# =============================================================================

variable "environment" {
  description = "Environment label written into the generated files."
  type        = string
  default     = "dev"

  # DEMO (change detection): run `terraform plan -var environment=prod`
  # and show that only the resources that use this value want to change.
}

variable "team" {
  description = "Team that owns the app. Used in the welcome file."
  type        = string
  default     = "platform"
}

variable "output_dir" {
  description = "Folder where the generated files are written."
  type        = string
  default     = "generated"
}
