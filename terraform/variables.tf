variable "environment" {
  description = "Identificador da stack local."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment deve ser dev, staging ou prod."
  }
}

variable "app_image" {
  description = "Imagem imutável da API no GHCR."
  type        = string
  default     = "ghcr.io/veronicarsfranca/ufla-shop:1.0.0"

  validation {
    condition     = can(regex("^ghcr\\.io/.+:.+$", var.app_image))
    error_message = "app_image deve usar uma imagem do GHCR com tag explícita."
  }
}

variable "app_port" {
  description = "Porta local da API."
  type        = number
  default     = 8080

  validation {
    condition     = var.app_port >= 1024 && var.app_port <= 65535
    error_message = "app_port deve estar entre 1024 e 65535."
  }
}

variable "db_port" {
  description = "Porta local do PostgreSQL."
  type        = number
  default     = 5433

  validation {
    condition     = var.db_port >= 1024 && var.db_port <= 65535
    error_message = "db_port deve estar entre 1024 e 65535."
  }
}

variable "redis_port" {
  description = "Porta local do Redis."
  type        = number
  default     = 6380

  validation {
    condition     = var.redis_port >= 1024 && var.redis_port <= 65535
    error_message = "redis_port deve estar entre 1024 e 65535."
  }
}

variable "db_password" {
  description = "Senha local do PostgreSQL, fornecida por TF_VAR_db_password."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 12
    error_message = "A senha local precisa ter pelo menos 12 caracteres."
  }
}
