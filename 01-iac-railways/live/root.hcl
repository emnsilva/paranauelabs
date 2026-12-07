# 01-iac-railways/live/root.hcl

locals {
  cloud = basename(get_terragrunt_dir())
  env   = get_env("ENVIRONMENT")
  tool  = get_env("TG_TOOL", "terraform")
  
  state_key = "${path_relative_to_include()}/${local.env}/${local.tool}/terraform.tfstate"
}

remote_state {
  backend = local.cloud == "azure" ? "azurerm" : (local.cloud == "gcp" ? "gcs" : "s3")

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  # ⬇️ ADICIONE ESTA LINHA AQUI ⬇️
  # Diz ao Terragrunt para criar o backend caso não exista
  bootstrap = true

  config = merge(
    # AWS e OCI
    local.cloud == "aws" || local.cloud == "oci" ? {
      bucket       = "paranauelabs-terragrunt-state"
      key          = local.state_key
      region       = "sa-east-1"
      encrypt      = true
      use_lockfile = true
    } : {},

    # Azure
    local.cloud == "azure" ? {
      resource_group_name  = "rg-paranauelabs-state"
      storage_account_name = "stparanauelabsstate"
      container_name       = "tfstate"
      key                  = local.state_key
    } : {},

    # GCP
    local.cloud == "gcp" ? {
      bucket = "paranauelabs-terragrunt-state-gcp"
      prefix = "${path_relative_to_include()}/${local.env}/${local.tool}"
    } : {}
  )
}