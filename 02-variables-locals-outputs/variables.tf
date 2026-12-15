# Demo 1: Primitive types
variable "project" {
  type    = string
  default = "webapp"
}

variable "replica_count" {
  type    = number
  default = 2

  validation {
    condition     = var.replica_count >= 1 && var.replica_count <= 5
    error_message = "replica_count must be between 1 and 5."
  }
}

variable "create_readme" {
  type    = bool
  default = true
}

# Demo 2: Validation
variable "environment" {
  type    = string
  default = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

# Demo 3: Required (no default)
variable "owner" {
  type = string
}

# Demo 4: Collections
variable "regions" {
  type    = list(string)
  default = ["southeastasia", "eastasia"]
}

variable "tags" {
  type    = map(string)
  default = {}
}

# Demo 5: Object
variable "app_settings" {
  type = object({
    port         = number
    log_level    = string
    enable_https = bool
  })
  default = {
    port         = 8080
    log_level    = "info"
    enable_https = false
  }
}

# Demo 6: Sensitive, set with: export TF_VAR_api_token=demo-token-123
variable "api_token" {
  type      = string
  sensitive = true
}
