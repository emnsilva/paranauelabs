resource "azurerm_storage_account" "primary" {
  name                     = "stparanauelabs${var.environment}"
  resource_group_name      = azurerm_resource_group.rg_primary.name
  location                 = azurerm_resource_group.rg_primary.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  
  tags = {
    Project     = "paranauelabs"
    Environment = var.environment
    ManagedBy   = "Paranauê Labs"
  }
}

resource "azurerm_storage_container" "primary" {
  name                  = "lab-data-${var.environment}"
  storage_account_id    = azurerm_storage_account.primary.id
  container_access_type = "private"
}