terraform {
  required_version = ">= 1.10.0"

  cloud {
    workspaces {
      project = "learn-terraform"
      tags = {
        course = "terraform-foundations"
      }
    }
  }

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}

provider "azurerm" {
  use_cli = false
  features {}
}
