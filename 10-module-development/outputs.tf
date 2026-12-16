output "vnet_name" {
  value = module.network.vnet_name
}

output "subnets" {
  value = module.network.subnets
}

output "storage_account" {
  value = module.storage.name
}

output "blob_endpoint" {
  value = module.storage.blob_endpoint
}
