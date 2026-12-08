# 01-iac-railways/live/root.hcl

locals {
  # Identifica a cloud pela pasta atual (aws, azure, gcp, oci)
  cloud = basename(get_terragrunt_dir())
  
  # Variáveis injetadas pela pipeline do GitHub Actions
  env   = get_env("ENVIRONMENT")
  tool  = get_env("TG_TOOL", "terraform")
  
  # Caminho do state (comum a todos os backends)
  # Ex: /aws/dev/terraform/terraform.tfstate
  state_key = "${path_relative_to_include()}/${local.env}/${local.tool}/terraform.tfstate"
}

remote_state {
  # Escolhe o backend nativo de cada cloud
  backend = local.cloud == "azure" ? "azurerm" : (local.cloud == "gcp" ? "gcs" : "s3")

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  # O bootstrap automático é ativado via flag --backend-bootstrap no pipeline
  
  config = merge(
    # --- AWS e OCI (S3 Compatível) ---
    local.cloud == "aws" || local.cloud == "oci" ? {
      bucket       = "paranauelabs-terragrunt-state"
      key          = local.state_key
      region       = "sa-east-1"
      encrypt      = true
      use_lockfile = true
    } : {},

    # --- Azure ---
    local.cloud == "azure" ? {
      resource_group_name  = "rg-paranauelabs-state"
      storage_account_name = "stparanauelabsstate"
      container_name       = "tfstate"
      key                  = local.state_key
      # A location é OBRIGATÓRIA para o bootstrap criar os recursos
      location             = "brazilsouth" 
    } : {},

    # --- GCP ---
    local.cloud == "gcp" ? {
      bucket = "paranauelabs-terragrunt-state-gcp"
      # GCS usa 'prefix' em vez de 'key'
      prefix = local.state_key
      # A location é necessária para o bootstrap criar o bucket
      location = "southamerica-east1"
    } : {}
  )
}