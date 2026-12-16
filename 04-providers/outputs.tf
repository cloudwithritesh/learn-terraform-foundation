output "pet_name" {
  value = random_pet.name.id
}

output "terraform_latest" {
  value = jsondecode(data.http.terraform_latest.response_body).current_version
}

output "regions" {
  value = {
    default = data.aws_region.default.region
    sydney  = data.aws_region.sydney.region
  }
}
