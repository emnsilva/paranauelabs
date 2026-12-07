variable "environment" {
  description = "Nome do ambiente (ex: dev, staging, prod). Injetado via pipeline."
  type        = string
  default     = "dev"
}

variable "gcp_region_primary" {
  description = "Região primária do GCP."
  type        = string
  default     = "southamerica-east1"
}

variable "gcp_region_secondary" {
  description = "Região secundária do GCP para DR."
  type        = string
  default     = "us-east1"
}

variable "project_id" {
  description = "ID do projeto do GCP. Injetado via pipeline."
  type        = string
}

variable "billing_account_id" {
  description = "ID da conta de faturamento do GCP."
  type        = string
}

# --- FinOps ---
variable "billing_email" {
  description = "E-mail para receber os alertas de Budget."
  type        = string
  default     = "seu-email@exemplo.com"
}

variable "enable_budget_alerts" {
  description = "Ativa a criação do Budget mensal."
  type        = bool
  default     = true
}

variable "enable_auto_shutdown_compute" {
  description = "Ativa o desligamento automático da VM fora do horário comercial."
  type        = bool
  default     = true
}

variable "multi_az" {
  description = "Provisiona recursos Multi-AZ (Zonas)."
  type        = bool
  default     = false
}