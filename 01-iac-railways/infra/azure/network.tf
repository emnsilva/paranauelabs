# 1. Região Primária
resource "azurerm_resource_group" "rg_primary" {
  name     = "rg-paranauelabs-${var.environment}-primary"
  location = var.azure_region_primary
  tags = {
    Project     = "paranauelabs"
    Environment = var.environment
    ManagedBy   = "Paranauê Labs"
  }
}

resource "azurerm_virtual_network" "vnet_primary" {
  name                = "vnet-primary-${var.environment}"
  address_space       = ["10.2.0.0/16"]
  location            = azurerm_resource_group.rg_primary.location
  resource_group_name = azurerm_resource_group.rg_primary.name
  tags = {
    Project     = "paranauelabs"
    Environment = var.environment
    ManagedBy   = "Paranauê Labs"
  }
}

resource "azurerm_subnet" "public_primary" {
  name                 = "subnet-public-${var.environment}"
  resource_group_name  = azurerm_resource_group.rg_primary.name
  virtual_network_name = azurerm_virtual_network.vnet_primary.name
  address_prefixes     = ["10.2.1.0/24"]
}

resource "azurerm_subnet" "private_primary" {
  name                 = "subnet-private-${var.environment}"
  resource_group_name  = azurerm_resource_group.rg_primary.name
  virtual_network_name = azurerm_virtual_network.vnet_primary.name
  address_prefixes     = ["10.2.2.0/24"]
}

resource "azurerm_network_security_group" "nsg_compute_primary" {
  name                = "nsg-compute-${var.environment}"
  location            = azurerm_resource_group.rg_primary.location
  resource_group_name = azurerm_resource_group.rg_primary.name

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    Project     = "paranauelabs"
    Environment = var.environment
    ManagedBy   = "Paranauê Labs"
  }
}

resource "azurerm_subnet_network_security_group_association" "private_primary" {
  subnet_id                 = azurerm_subnet.private_primary.id
  network_security_group_id = azurerm_network_security_group.nsg_compute_primary.id
}

# 2. Região Secundária (DR)
resource "azurerm_resource_group" "rg_secondary" {
  name     = "rg-paranauelabs-${var.environment}-secondary"
  location = var.azure_region_secondary
  tags = {
    Project     = "paranauelabs"
    Environment = var.environment
    ManagedBy   = "Paranauê Labs"
  }
}

resource "azurerm_virtual_network" "vnet_secondary" {
  name                = "vnet-secondary-${var.environment}"
  address_space       = ["10.3.0.0/16"]
  location            = azurerm_resource_group.rg_secondary.location
  resource_group_name = azurerm_resource_group.rg_secondary.name
  tags = {
    Project     = "paranauelabs"
    Environment = var.environment
    ManagedBy   = "Paranauê Labs"
  }
}