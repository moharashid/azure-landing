resource "azurerm_private_dns_zone" "blob" {
  provider            = azurerm.connectivity
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.connectivity.name

  tags = {
    environment = "platform"
    managed_by  = "terraform"
    layer       = "connectivity"
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "blob_hub" {
  provider              = azurerm.connectivity
  name                  = "link-hub"
  resource_group_name   = azurerm_resource_group.connectivity.name
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  virtual_network_id    = azurerm_virtual_network.hub.id
  registration_enabled  = false
}

resource "azurerm_private_dns_zone_virtual_network_link" "blob_team_a_nonprod" {
  name                  = "link-team-a-nonprod"
  provider              = azurerm.connectivity
  resource_group_name   = azurerm_resource_group.connectivity.name
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  virtual_network_id    = azurerm_virtual_network.team_a_nonprod.id
  registration_enabled  = false
}