resource "azurerm_storage_account" "this" {
  name                            = var.name
  resource_group_name             = var.resource_group.name
  location                        = var.resource_group.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    virtual_network_subnet_ids = var.allowed_subnets[*].id
  }

  lifecycle {
    # Assumption: every subnet we allow has the storage service endpoint
    precondition {
      condition     = alltrue([for s in var.allowed_subnets : contains(s.service_endpoints, "Microsoft.Storage")])
      error_message = "Every allowed subnet needs the Microsoft.Storage service endpoint."
    }

    # Guarantee: callers can rely on the account being closed to the internet
    postcondition {
      condition     = self.network_rules[0].default_action == "Deny" && !self.allow_nested_items_to_be_public
      error_message = "Storage account ${self.name} must deny public access."
    }
  }
}

resource "azurerm_storage_container" "this" {
  for_each = var.containers

  name               = each.key
  storage_account_id = azurerm_storage_account.this.id
}
