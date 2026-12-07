provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }

  # O provider azurerm lê automaticamente as variáveis ARM_CLIENT_ID,
  # ARM_TENANT_ID, ARM_SUBSCRIPTION_ID e ARM_OIDC_TOKEN_FILE_PATH
  # injetadas pelo pipeline.
  use_oidc = true
}