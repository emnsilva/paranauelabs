provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  # O provider azurerm lê automaticamente as variáveis ARM_* do ambiente
  use_oidc = true
}