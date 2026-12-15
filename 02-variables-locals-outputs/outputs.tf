output "name_prefix" {
  value = local.name_prefix
}

output "config_file" {
  value = local_file.app_config.filename
}

output "replica_files" {
  value = local_file.replica[*].filename
}

output "common_tags" {
  value = local.common_tags
}

# Demo 10: Remove sensitive = true and run plan
output "api_token" {
  value     = var.api_token
  sensitive = true
}
