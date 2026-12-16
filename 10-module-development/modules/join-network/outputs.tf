output "vnet_id" {
  value = data.azurerm_virtual_network.this.id
}

output "vnet_name" {
  value = data.azurerm_virtual_network.this.name
}

output "subnets" {
  value = {
    for k, s in data.azurerm_subnet.this : k => {
      id                = s.id
      service_endpoints = s.service_endpoint[*].service
    }
  }
}
