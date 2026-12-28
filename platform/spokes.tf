data "azurerm_resource_group" "team_a_nonprod" {
  name = "rg-team-a-nonprod"
}

resource "azurerm_virtual_network" "team_a_nonprod" {
  name                = "vnet-team-a-nonprod-san"
  location            = data.azurerm_resource_group.team_a_nonprod.location
  resource_group_name = data.azurerm_resource_group.team_a_nonprod.name
  address_space       = ["10.20.64.0/24"]
  depends_on          = [azurerm_network_watcher.san]

  tags = {
    environment = "nonprod"
    team        = "team-a"
    managed_by  = "terraform"
  }
}

resource "azurerm_subnet" "team_a_private_endpoints" {
  name                            = "snet-private-endpoints"
  resource_group_name             = data.azurerm_resource_group.team_a_nonprod.name
  virtual_network_name            = azurerm_virtual_network.team_a_nonprod.name
  address_prefixes                = ["10.20.64.64/26"]
  default_outbound_access_enabled = false
}

resource "azurerm_virtual_network_peering" "hub_to_team_a_nonprod" {
  provider                     = azurerm.connectivity
  name                         = "peer-hub-to-team-a-nonprod"
  resource_group_name          = azurerm_resource_group.connectivity.name
  virtual_network_name         = azurerm_virtual_network.hub.name
  remote_virtual_network_id    = azurerm_virtual_network.team_a_nonprod.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = false
}

resource "azurerm_virtual_network_peering" "team_a_nonprod_to_hub" {
  name                         = "peer-team-a-nonprod-to-hub"
  resource_group_name          = data.azurerm_resource_group.team_a_nonprod.name
  virtual_network_name         = azurerm_virtual_network.team_a_nonprod.name
  remote_virtual_network_id    = azurerm_virtual_network.hub.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = false
}