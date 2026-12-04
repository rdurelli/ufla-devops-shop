output "container_id" {
  description = "ID do container criado pelo módulo."
  value       = docker_container.this.id
}

output "container_name" {
  description = "Nome do container criado pelo módulo."
  value       = docker_container.this.name
}
