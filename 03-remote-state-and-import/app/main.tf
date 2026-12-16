data "terraform_remote_state" "network" {
  backend = "local"

  config = {
    path = "../network/terraform.tfstate"
  }
}

locals {
  network = data.terraform_remote_state.network.outputs
}

resource "local_file" "app_config" {
  filename = "${path.module}/generated/app-config.json"
  content = jsonencode({
    vpc    = local.network.vpc_name
    vlan   = local.network.vlan_id
    subnet = local.network.subnet_cidr
  })
}

output "network" {
  value = local.network
}
