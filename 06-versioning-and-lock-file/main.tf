resource "random_pet" "name" {
  length = 2
}

module "child" {
  source = "./child"
}
