output "app_url" {
  description = "URL local da aplicação."
  value       = "http://localhost:${var.app_port}"
}

output "health_url" {
  description = "Endpoint de saúde da API."
  value       = "http://localhost:${var.app_port}/health"
}

output "database_url_local" {
  description = "Referência de conexão local; substitua o marcador pela senha configurada no terminal."
  value       = "postgresql://postgres:<senha-local>@localhost:${var.db_port}/loja"
}

output "redis_url_local" {
  description = "URL local do Redis."
  value       = "redis://localhost:${var.redis_port}/0"
}
