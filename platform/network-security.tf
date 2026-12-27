# Hub
resource "azurerm_network_security_group" "nsg_hub_shared" {
  provider            = azurerm.connectivity
  name                = "nsg-hub-shared"
  location            = azurerm_resource_group.connectivity.location
  resource_group_name = azurerm_resource_group.connectivity.name

  tags = {
    environment = "platform"
    managed_by  = "terraform"
    layer       = "connectivity"
  }
}

resource "azurerm_subnet_network_security_group_association" "hub_shared" {
  provider                  = azurerm.connectivity
  subnet_id                 = azurerm_subnet.hub_shared.id
  network_security_group_id = azurerm_network_security_group.nsg_hub_shared.id
}

resource "azurerm_network_security_group" "nsg_team_a_nonprod_pe" {
  name                = "nsg-team-a-nonprod-pe"
  location            = data.azurerm_resource_group.team_a_nonprod.location
  resource_group_name = data.azurerm_resource_group.team_a_nonprod.name
  tags = {
    environment = "nonprod"
    team        = "team-a"
    managed_by  = "terraform"
  }
}

resource "azurerm_subnet_network_security_group_association" "team_a_nonprod_pe" {
  subnet_id                 = azurerm_subnet.team_a_private_endpoints.id
  network_security_group_id = azurerm_network_security_group.nsg_team_a_nonprod_pe.id
}