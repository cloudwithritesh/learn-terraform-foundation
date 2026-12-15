environment   = "prod"
replica_count = 3
regions       = ["southeastasia", "eastasia", "australiaeast"]

app_settings = {
  port         = 443
  log_level    = "warn"
  enable_https = false
}
