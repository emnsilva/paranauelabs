variable "environment" {
  type    = string
  default = "dev"
}

variable "region" {
  type    = string
  default = "sa-saopaulo-1"
}

# Autenticação OCI (API Key)
variable "tenancy_ocid" {
  type      = string
  sensitive = true
}
variable "user_ocid" {
  type      = string
  sensitive = true
}
variable "fingerprint" {
  type      = string
  sensitive = true
}
variable "private_key_path" {
  type      = string
  sensitive = true
}
variable "compartment_ocid" {
  type      = string
  sensitive = true
}

# FinOps
variable "billing_email" {
  type    = string
  default = "seu-email@exemplo.com"
}
variable "enable_budget_alerts" {
  type    = bool
  default = true
}