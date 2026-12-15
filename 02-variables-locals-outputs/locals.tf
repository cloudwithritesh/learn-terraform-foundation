locals {
  name_prefix   = "${var.project}-${var.environment}"
  is_production = var.environment == "prod"
  https_enabled = local.is_production ? true : var.app_settings.enable_https

  common_tags = merge(var.tags, {
    environment = var.environment
    owner       = var.owner
    managed_by  = "terraform"
  })
}
