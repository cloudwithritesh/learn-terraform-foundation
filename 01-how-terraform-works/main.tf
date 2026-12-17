# Demo 1: no dependencies
resource "random_pet" "app_name" {
  length = 2

  keepers = {
    environment = var.environment
  }
}

resource "random_pet" "app_name1" {
  length = 5

  keepers = {
    environment = var.environment
  }
}

# resource "random_integer" "port" {
#   min = 8000
#   max = 8999
# }

resource "random_id" "build" {
  byte_length = 4
}

# Demo 2: implicit dependency
resource "local_file" "app_config" {
  filename = "${path.module}/${var.output_dir}/app-config.json"
  content = jsonencode({
    app_name    = random_pet.app_name.id
   # port        = random_integer.port.result
    environment = var.environment
  })
}

# Demo 3: explicit dependency
resource "local_file" "welcome" {
  filename = "${path.module}/${var.output_dir}/welcome.txt"
  content  = "Welcome ${var.team} team. Env: ${var.environment}. Build: ${random_id.build.hex}\n"

  depends_on = [local_file.app_config]
}

# Demo 4: count
# resource "local_file" "notes" {
#   count    = 3
#   filename = "${path.module}/${var.output_dir}/note-${count.index}.txt"
#   content  = "Note ${count.index}"
# }
