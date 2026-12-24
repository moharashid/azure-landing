data "azurerm_policy_definition" "not_allowed_resource_types" {
  display_name = "Not allowed resource types"
}

locals {
  costly_resource_types = [
    "Microsoft.Network/azureFirewalls",
    "Microsoft.Network/natGateways",
    "Microsoft.Network/bastionHosts",
    "Microsoft.Network/virtualNetworkGateways",
    "Microsoft.Network/applicationGateways",
    "Microsoft.Network/ddosProtectionPlans",
    "Microsoft.Network/virtualHubs",
  ]
}

resource "azurerm_management_group_policy_assignment" "deny_costly_types" {
  name                 = "deny-costly-types"
  display_name         = "Deny costly resource types"
  description          = "Blocks hourly-billed network resources. Use a time-limited exemption to test them."
  management_group_id  = azurerm_management_group.lz.id
  policy_definition_id = data.azurerm_policy_definition.not_allowed_resource_types.id
  enforce              = true

  parameters = jsonencode({
    listOfResourceTypesNotAllowed = { value = local.costly_resource_types }
    effect                        = { value = "Deny" }
  })
}