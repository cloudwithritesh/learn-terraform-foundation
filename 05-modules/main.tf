module "web" {
  source = "./modules/app"

  name = "web"
  port = 8080
}

module "api" {
  source = "./modules/app"

  name     = "api"
  port     = 9090
  replicas = 2
}

# Demo: count on a module
# module "worker" {
#   source = "./modules/app"
#   count  = 3
#
#   name = "worker-${count.index}"
#   port = 7000 + count.index
# }

resource "local_file" "inventory" {
  filename = "${path.module}/generated/inventory.txt"
  content  = "${module.web.endpoint}\n${module.api.endpoint}\n"
}
