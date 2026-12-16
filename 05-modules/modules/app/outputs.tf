output "name" {
  value = local.full_name
}

output "endpoint" {
  value = "http://${local.full_name}:${var.port}"
}

output "replica_files" {
  value = local_file.replica[*].filename
}
