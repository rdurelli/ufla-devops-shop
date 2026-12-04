variable "container_name" {
  type        = string
  description = "Nome do container Docker."
}

variable "image" {
  type        = string
  description = "Imagem Docker com tag explícita."
}

variable "network_name" {
  type        = string
  description = "Nome ou ID da rede Docker."
}

variable "network_aliases" {
  type        = list(string)
  description = "Aliases DNS do container na rede."
  default     = []
}

variable "internal_port" {
  type        = number
  description = "Porta interna do serviço."
}

variable "external_port" {
  type        = number
  description = "Porta local publicada; null mantém a porta apenas na rede Docker."
  default     = null
  nullable    = true
}

variable "environment" {
  type        = map(string)
  description = "Variáveis de ambiente do container."
  default     = {}
  sensitive   = true
}

variable "volume_name" {
  type        = string
  description = "Volume Docker nomeado opcional."
  default     = null
  nullable    = true
}

variable "volume_target" {
  type        = string
  description = "Diretório do container para montar volume."
  default     = null
  nullable    = true
}
