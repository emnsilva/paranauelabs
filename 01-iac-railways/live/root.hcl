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
      bucket   = "paranauelabs-terragrunt-state-gcp"
      prefix   = local.state_key
      location = "southamerica-east1"
      # Adicione esta linha:
      project  = get_env("TF_VAR_project_id")
    } : {}
  )
}

    # --- OCI ---
    local.cloud == "oci" ? {
      bucket   = "paranauelabs-terragrunt-state-oci"
      key      = local.state_key
      region   = "sa-saopaulo-1"
      encrypt  = true
      
      # Configurações específicas do OCI (S3 Compatibility)
      endpoint                    = "https://${get_env("OCI_NAMESPACE")}.compat.objectstorage.sa-saopaulo-1.oraclecloud.com"
      access_key                  = get_env("OCI_ACCESS_KEY")
      secret_key                  = get_env("OCI_SECRET_KEY")
      skip_credentials_validation = true
      skip_region_validation      = true
      skip_requesting_account_id  = true
      skip_metadata_api_check     = true
      skip_s3_checksum            = true
    } : {},