locals {
  # Demo 1: basic expressions
  name     = "app-${var.environment}"
  is_prod  = var.environment == "prod"
  replicas = local.is_prod ? 3 : 1
  capacity = local.replicas * 2 + 1

  # Demo 2: for expressions
  upper_apps    = [for app in var.apps : upper(app)]
  app_ports     = { for i, app in var.apps : app => 8080 + i }
  admin_users   = [for name, user in var.users : name if user.is_admin]
  regular_users = { for name, user in var.users : name => user if !user.is_admin }

  # Demo 3: functions
  highest_port = max(values(local.app_ports)...)
}
