resource "docker_network" "app" {
  name = "ufla-shop-${var.environment}-network"
}

resource "docker_volume" "postgres_data" {
  name = "ufla-shop-${var.environment}-postgres-data"
}

module "database" {
  source = "./modules/container"

  container_name  = "ufla-shop-${var.environment}-db"
  image           = "postgres:16-alpine"
  network_name    = docker_network.app.name
  network_aliases = ["db"]
  internal_port   = 5432
  external_port   = var.db_port
  environment = {
    POSTGRES_DB       = "loja"
    POSTGRES_USER     = "postgres"
    POSTGRES_PASSWORD = var.db_password
  }
  volume_name   = docker_volume.postgres_data.name
  volume_target = "/var/lib/postgresql/data"
}

module "cache" {
  source = "./modules/container"

  container_name  = "ufla-shop-${var.environment}-cache"
  image           = "redis:7-alpine"
  network_name    = docker_network.app.name
  network_aliases = ["cache"]
  internal_port   = 6379
  external_port   = var.redis_port
  environment     = {}
}

module "application" {
  source = "./modules/container"

  container_name  = "ufla-shop-${var.environment}-api"
  image           = var.app_image
  network_name    = docker_network.app.name
  network_aliases = ["api"]
  internal_port   = 8000
  external_port   = var.app_port
  environment = {
    DATABASE_URL = "postgresql://postgres:${urlencode(var.db_password)}@db:5432/loja"
    REDIS_URL    = "redis://cache:6379/0"
  }
  depends_on = [module.database, module.cache]
}
