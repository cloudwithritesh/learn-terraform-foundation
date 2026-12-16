terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }

  backend "azurerm" {
    container_name   = "tfstate"
    key              = "git-workflow.tfstate"
    use_azuread_auth = true
  }
}

provider "azurerm" {
  features {}
}
