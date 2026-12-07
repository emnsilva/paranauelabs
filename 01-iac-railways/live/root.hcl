# 01-iac-railways/live/root.hcl

# Descobre em qual pasta estamos (aws, azure, gcp ou oci)
locals {
  cloud = basename(get_terragrunt_dir())
}

remote_state {
  # Escolhe o backend nativo de cada cloud
  backend = local.cloud == "azure" ? "azurerm" : (local.cloud == "gcp" ? "gcs" : "s3")

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    # Configurações específicas por cloud
    bucket = "paranauelabs-terragrunt-state"
    key    = "${path_relative_to_include()}/${get_env("ENVIRONMENT")}/${get_env("TG_TOOL", "terraform")}/terraform.tfstate"
    encrypt = true
    
    # AWS e OCI (S3 compatível)
    region       = "sa-east-1"
    use_lockfile = local.cloud != "azure" && local.cloud != "gcp" ? true : null
    
    # Azure (azurerm) e GCP (gcs) usam outros parâmetros
    # Nota: Para o Azure, o bucket é o nome do Container, e ele precisa de resource_group_name
    # Se você não tiver uma Storage Account para o state no Azure, precisará criar.
    resource_group_name = local.cloud == "azure" ? "rg-paranauelabs-state" : null
    
    # Se o GCP precisar de credenciais específicas, use o GOOGLE_APPLICATION_CREDENTIALS do ambiente
  }
}