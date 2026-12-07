variable "environment" {
  description = "Nome do ambiente (ex: dev, staging, prod). Injetado via pipeline."
  type        = string
  default     = "dev"
}

variable "azure_region_primary" {
  description = "Região primária do Azure."
  type        = string
  default     = "brazilsouth"
}

variable "azure_region_secondary" {
  description = "Região secundária do Azure para DR."
  type        = string
  default     = "eastus"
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
  description = "Provisiona recursos Multi-AZ (Availability Zones)."
  type        = bool
  default     = false
}