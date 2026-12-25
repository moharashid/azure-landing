provider "azurerm" {
  features {}
  storage_use_azuread = true
}

provider "azurerm" {
  alias               = "connectivity"
  features {}
  storage_use_azuread = true
  subscription_id     = var.connectivity_subscription_id
}