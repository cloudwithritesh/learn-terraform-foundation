terraform {
  required_version = ">= 1.5.0"

  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }

    # Local name built from namespace + type, as if another "http" provider existed
    hashicorp-http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }

    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}
