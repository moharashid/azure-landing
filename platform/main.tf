resource "azurerm_resource_group" "connectivity" {
  name     = "rg-connectivity"
  location = "southafricanorth"

  tags = {
    environment = "platform"
    managed_by  = "terraform"
    layer       = "connectivity"
  }
}