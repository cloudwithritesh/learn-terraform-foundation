resource "local_file" "app_config" {
  filename = "${path.module}/generated/${local.name_prefix}-config.json"
  content = jsonencode({
    name          = local.name_prefix
    owner         = var.owner
    port          = var.app_settings.port
    log_level     = var.app_settings.log_level
    https_enabled = local.https_enabled
    primary       = var.regions[0]
    regions       = var.regions
    tags          = local.common_tags
  })
}

# Demo 7: Number drives count
resource "local_file" "replica" {
  count    = var.replica_count
  filename = "${path.module}/generated/${local.name_prefix}-replica-${count.index}.txt"
  content  = "Replica ${count.index}\n"
}

# Demo 8: Bool turns a resource on or off
resource "local_file" "readme" {
  count    = var.create_readme ? 1 : 0
  filename = "${path.module}/generated/README.txt"
  content  = "${local.name_prefix} owned by ${var.owner}\n"
}

# Demo 9: Sensitive value hidden in plan
resource "local_sensitive_file" "secret" {
  filename = "${path.module}/generated/${local.name_prefix}.env"
  content  = "API_TOKEN=${var.api_token}\n"
}
