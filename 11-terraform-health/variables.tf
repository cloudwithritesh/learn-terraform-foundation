variable "address_space" {
  type        = string
  description = "CIDR range for the VNet."
  default     = "10.30.0.0/16"

  validation {
    condition     = can(cidrhost(var.address_space, 0))
    error_message = "address_space must be a CIDR range, e.g. 10.30.0.0/16."
  }
}

variable "environment" {
  type        = string
  description = "Deployment environment."
  default     = "dev"

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

variable "location" {
  type        = string
  description = "Azure region for every resource."
  default     = "southeastasia"

  validation {
    condition     = contains(["southeastasia", "eastasia"], var.location)
    error_message = "Only southeastasia and eastasia are approved."
  }
}

variable "name" {
  type        = string
  description = "Short workload name used in resource names."
  default     = "health"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.name))
    error_message = "name must be 3 to 20 lowercase letters, numbers or hyphens."
  }
}

variable "tags" {
  type        = map(string)
  description = "Extra tags added to every resource."
  default     = {}
}
