# Default configuration: used by any azurerm_ resource without a provider argument
provider "azurerm" {
  subscription_id = var.subscription_id
  features {}
}

# Second configuration of the same provider, e.g. a DR subscription
provider "azurerm" {
  alias           = "dr"
  subscription_id = coalesce(var.dr_subscription_id, var.subscription_id)
  features {}
}
