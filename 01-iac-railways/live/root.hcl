# 01-iac-railways/live/root.hcl

locals {
  # Identifica a cloud pela pasta atual (aws, azure, gcp, oci)
  cloud = basename(get_terragrunt_dir())
  
  # Variáveis injetadas pela pipeline do GitHub Actions
  env   = get_env("ENVIRONMENT")
  tool  = get_env("TG_TOOL", "terraform")
  
  # Caminho do state (comum a todos os backends)
  state_key = "${path_relative_to_include()}/${local.env}/${local.tool}/terraform.tfstate"
}

remote_state {
  # Escolhe o backend nativo de cada cloud
  backend = local.cloud == "azure" ? "azurerm" : (local.cloud == "gcp" ? "gcs" : "s3")

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = merge(
    # --- AWS ---
    local.cloud == "aws" ? {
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
      location             = "brazilsouth" 
    } : {},

    # --- GCP ---
    local.cloud == "gcp" ? {
      bucket   = "paranauelabs-terragrunt-state-gcp"
      prefix   = local.state_key
      location = "southamerica-east1"
      project  = get_env("TF_VAR_project_id", "") # <-- Adicionado o fallback ""
    } : {},

    # --- OCI (S3 Compatível) ---
    local.cloud == "oci" ? {
      bucket   = "paranauelabs-terragrunt-state-oci"
      key      = local.state_key
      region   = "sa-saopaulo-1"
      encrypt  = true
      endpoint   = format("https://%s.compat.objectstorage.sa-saopaulo-1.oraclecloud.com", get_env("OCI_NAMESPACE", "")) # <-- Fallback ""
      access_key = get_env("AWS_ACCESS_KEY_ID", "") # <-- Fallback ""
      secret_key = get_env("AWS_SECRET_ACCESS_KEY", "") # <-- Fallback ""
      
      force_path_style            = true
      skip_credentials_validation = true
      skip_region_validation      = true
      skip_requesting_account_id  = true
      skip_metadata_api_check     = true
      skip_s3_checksum            = true
      
      skip_bucket_versioning             = true
      skip_bucket_ssencryption           = true
      skip_bucket_enforced_tls           = true
      skip_bucket_public_access_blocking = true
    } : {}
  )
}