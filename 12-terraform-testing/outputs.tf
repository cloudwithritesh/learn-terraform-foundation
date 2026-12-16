output "blob_endpoint" {
  value = azurerm_storage_account.this.primary_blob_endpoint
}

output "replication" {
  value = azurerm_storage_account.this.account_replication_type
}

output "storage_account_name" {
  value = azurerm_storage_account.this.name
}
