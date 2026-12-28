resource "azurerm_virtual_network" "hub" {
  provider            = azurerm.connectivity
  name                = "vnet-hub-san"
  location            = azurerm_resource_group.connectivity.location
  resource_group_name = azurerm_resource_group.connectivity.name
  address_space       = ["10.20.0.0/22"]
  depends_on          = [azurerm_network_watcher.san]
  tags = {
    environment = "platform"
    managed_by  = "terraform"
    layer       = "connectivity"
  }
}

resource "azurerm_subnet" "hub_shared" {
  provider                        = azurerm.connectivity
  name                            = "snet-shared"
  resource_group_name             = azurerm_resource_group.connectivity.name
  virtual_network_name            = azurerm_virtual_network.hub.name
  address_prefixes                = ["10.20.1.0/24"]
  default_outbound_access_enabled = false
}