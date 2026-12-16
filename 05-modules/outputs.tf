output "web_endpoint" {
  value = module.web.endpoint
}

output "api_endpoint" {
  value = module.api.endpoint
}

output "api_replicas" {
  value = module.api.replica_files
}
