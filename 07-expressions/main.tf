# Demo 4: count
resource "local_file" "by_count" {
  count    = length(var.apps)
  filename = "${path.module}/generated/count/${var.apps[count.index]}.txt"
  content  = "${var.apps[count.index]} is index ${count.index}\n"
}

# Demo 5: for_each over a set
resource "local_file" "by_set" {
  for_each = toset(var.apps)
  filename = "${path.module}/generated/set/${each.key}.txt"
  content  = "${each.key}\n"
}

# Demo 6: for_each over a map
resource "local_file" "by_map" {
  for_each = var.regions
  filename = "${path.module}/generated/regions/${each.key}.txt"
  content  = "${each.key} = ${each.value}\n"
}

# Demo 7: templatefile
resource "local_file" "nginx" {
  filename = "${path.module}/generated/nginx.conf"
  content = templatefile("${path.module}/nginx.conf.tftpl", {
    name  = local.name
    ports = local.app_ports
  })
}

# Demo 8: dynamic block
data "archive_file" "bundle" {
  type        = "zip"
  output_path = "${path.module}/generated/bundle.zip"

  dynamic "source" {
    for_each = local.app_ports
    content {
      filename = "${source.key}.conf"
      content  = "port=${source.value}\n"
    }
  }
}
