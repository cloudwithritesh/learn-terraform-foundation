output "vnet_name" {
  value = random_pet.vnet.id
}

output "vlan_id" {
  value = random_integer.vlan.result
}

output "subnet_cidr" {
  value = random_shuffle.subnet.result[0]
}
