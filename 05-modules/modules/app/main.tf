resource "random_pet" "suffix" {
  length = 1
}

locals {
  full_name = "${var.name}-${var.environment}-${random_pet.suffix.id}"
}

resource "local_file" "config" {
  filename = "${path.root}/generated/${var.name}.json"
  content = jsonencode({
    name        = local.full_name
    port        = var.port
    environment = var.environment
  })
}

resource "local_file" "replica" {
  count    = var.replicas
  filename = "${path.root}/generated/${var.name}-${count.index}.txt"
  content  = "${local.full_name} replica ${count.index}\n"
}
