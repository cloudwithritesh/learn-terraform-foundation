output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "tags" {
  value = azurerm_resource_group.this.tags
}

output "vnet_id" {
  value = azurerm_virtual_network.this.id
}
