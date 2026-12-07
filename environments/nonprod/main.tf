module "rg" {
  source   = "../../modules/azurerm_resource_group"
  name     = "rg-landingzone-${var.environment}"
  location = var.location
  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

module "vnet" {
  source              = "../../modules/azurerm_virtual_network"
  name                = "vnet-spoke-${var.environment}"
  location            = var.location
  resource_group_name = module.rg.name
  address_space       = ["10.10.0.0/16"]
}

module "frontend_subnet" {
  source               = "../../modules/azurerm_subnet"
  name                 = "snet-frontend"
  resource_group_name  = module.rg.name
  virtual_network_name = module.vnet.name
  address_prefixes     = ["10.10.1.0/24"]
}

module "backend_subnet" {
  source               = "../../modules/azurerm_subnet"
  name                 = "snet-backend"
  resource_group_name  = module.rg.name
  virtual_network_name = module.vnet.name
  address_prefixes     = ["10.10.2.0/24"]
}
