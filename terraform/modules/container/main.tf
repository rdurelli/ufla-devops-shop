resource "docker_image" "this" {
  name         = var.image
  keep_locally = true
}

resource "docker_container" "this" {
  name    = var.container_name
  image   = docker_image.this.image_id
  env     = [for key, value in var.environment : "${key}=${value}"]
  restart = "unless-stopped"

  networks_advanced {
    name    = var.network_name
    aliases = var.network_aliases
  }

  dynamic "ports" {
    for_each = var.external_port == null ? [] : [var.external_port]
    content {
      internal = var.internal_port
      external = ports.value
      ip       = "127.0.0.1"
    }
  }

  dynamic "mounts" {
    for_each = var.volume_name == null ? [] : [var.volume_name]
    content {
      type   = "volume"
      source = mounts.value
      target = var.volume_target
    }
  }
}
