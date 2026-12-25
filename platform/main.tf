resource "azurerm_resource_group" "connectivity" {
  name     = "rg-connectivity"
  location = "southafricanorth"
  provider = azurerm.connectivity

  tags = {
    environment = "platform"
    managed_by  = "terraform"
    layer       = "connectivity"
  }
}