output "app_name" {
  value = random_pet.app_name.id
}

output "app_name1" {
  value = random_pet.app_name1.keepers.environment
}

# output "app_port" {
#   value = random_integer.port.result
# }

output "build_id" {
  value = random_id.build.hex
}
