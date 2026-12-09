resource "azurerm_user_assigned_identity" "vm_identity" {
  name                = "id-vm-${var.environment}"
  location            = azurerm_resource_group.rg_primary.location
  resource_group_name = azurerm_resource_group.rg_primary.name
  tags = {
    Project     = "paranauelabs"
    Environment = var.environment
    ManagedBy   = "Paranauê Labs"
  }
}

resource "azurerm_role_assignment" "storage_access" {
  scope                = azurerm_storage_account.primary.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.vm_identity.principal_id
  principal_type       = "ServicePrincipal"
}