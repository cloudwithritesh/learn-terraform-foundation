# =============================================================================
# outputs.tf : values Terraform prints after apply and saves in state
# =============================================================================
# Read them again any time with `terraform output` (no new apply needed),
# because they come straight from the state file.

output "app_name" {
  description = "Random name generated for the app."
  value       = random_pet.app_name.id
}

output "app_port" {
  description = "Random port generated for the app."
  value       = random_integer.port.result
}

output "config_file" {
  description = "Path of the generated config file."
  value       = local_file.app_config.filename
}

output "build_id" {
  description = "Random build id."
  value       = random_id.build.hex
}
