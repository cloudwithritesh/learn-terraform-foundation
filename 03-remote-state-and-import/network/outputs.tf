output "vpc_name" {
  value = random_pet.vpc.id
}

output "vlan_id" {
  value = random_integer.vlan.result
}

output "subnet_cidr" {
  value = random_shuffle.subnet.result[0]
}
