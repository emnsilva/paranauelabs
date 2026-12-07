variable "environment" {
  description = "Nome do ambiente (ex: dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "region" {
  description = "Região da Oracle Cloud"
  type        = string
  default     = "sa-saopaulo-1"
}

# --- Autenticação (API Key - Exceção arquitetural) ---
variable "tenancy_ocid" {
  description = "OCID da Tenancy da Oracle"
  type        = string
  sensitive   = true
}

variable "user_ocid" {
  description = "OCID do User da Oracle"
  type        = string
  sensitive   = true
}

variable "fingerprint" {
  description = "Fingerprint da API Key"
  type        = string
  sensitive   = true
}

variable "private_key_path" {
  description = "Caminho para o arquivo da chave privada da API Key (injetado pelo pipeline)."
  type        = string
  sensitive   = true
}

# --- Feature Flags (FinOps) ---
variable "enable_auto_shutdown_compute" {
  description = "Ativa o desligamento automático de instâncias."
  type        = bool
  default     = true
}