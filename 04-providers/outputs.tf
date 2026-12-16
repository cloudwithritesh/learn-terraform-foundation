output "pet_name" {
  value = random_pet.name.id
}

output "terraform_latest" {
  value = jsondecode(data.http.terraform_latest.response_body).current_version
}

output "resource_groups" {
  value = {
    primary = azurerm_resource_group.primary.id
    dr      = azurerm_resource_group.dr.id
  }
}
