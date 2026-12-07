# 01-iac-railways/live/root.hcl

locals {
  cloud = basename(get_terragrunt_dir())
  env   = get_env("ENVIRONMENT")
  tool  = get_env("TG_TOOL", "terraform")
  
  # Caminho base do state no bucket (comum a todos)
  state_key = "${path_relative_to_include()}/${local.env}/${local.tool}/terraform.tfstate"
}

remote_state {
  # Escolhe o backend nativo de cada cloud
  backend = local.cloud == "azure" ? "azurerm" : (local.cloud == "gcp" ? "gcs" : "s3")

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  # A mágica acontece aqui: merge() inclui apenas as chaves da cloud correta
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
      storage_account_name = "stparanauelabsstate" # Você precisará criar esse Storage Account
      container_name       = "tfstate"
      key                  = local.state_key
    } : {},

    # --- GCP ---
    local.cloud == "gcp" ? {
      bucket = "paranauelabs-terragrunt-state-gcp" # Buckets do GCS precisam ser globalmente únicos
      prefix = "${path_relative_to_include()}/${local.env}/${local.tool}"
    } : {}
  )
}