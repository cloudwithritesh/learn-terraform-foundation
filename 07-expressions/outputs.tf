output "count_files" {
  value = local_file.by_count[*].filename
}

output "set_files" {
  value = [for f in local_file.by_set : f.filename]
}

output "app_ports" {
  value = local.app_ports
}

output "bundle_size" {
  value = data.archive_file.bundle.output_size
}
