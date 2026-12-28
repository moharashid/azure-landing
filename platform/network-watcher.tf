resource "azurerm_resource_group" "network_watcher" {
  name     = "NetworkWatcherRG"
  location = "southafricanorth"

  tags = {
    environment = "platform"
    managed_by  = "terraform"
    layer       = "connectivity"
  }
}

resource "azurerm_network_watcher" "san" {
  name                = "NetworkWatcher_southafricanorth"
  location            = azurerm_resource_group.network_watcher.location
  resource_group_name = azurerm_resource_group.network_watcher.name

  tags = {
    environment = "platform"
    managed_by  = "terraform"
    layer       = "connectivity"
  }
}