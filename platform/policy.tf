# Built-in: "Not allowed resource types"
data "azurerm_policy_definition" "not_allowed_resource_types" {
  name = "6c112d4e-5bc7-47ae-a041-ea2d9dccd749"
}

# Built-in: "Allowed locations"
data "azurerm_policy_definition" "allowed_locations" {
  name = "e56962a6-4747-49cd-b67b-bf8b01975c4c"
}

# Built-in: "Require a tag on resource groups"
data "azurerm_policy_definition" "require_tags_on_rg" {
  name = "96670d01-0a4d-4649-9c89-2d3abc0a5025"
}

# Built-in: "Storage account public access should be disallowed"
data "azurerm_policy_definition" "storage_account_public_access_disabled" {
  name = "4fa4b6c0-31ca-4c0d-b10d-24b96f62a751"
}

data "azurerm_policy_definition" "allowed_rg_regions" {
  name = "e765b5de-1225-4ba3-bd56-1ac6695af988"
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

  allowed_regions = [
    "southafricanorth",
    "swedencentral",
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

resource "azurerm_management_group_policy_assignment" "allowed_regions" {
  name                 = "allowed-regions"
  display_name         = "Allowed regions"
  description          = "Restricts resource creation to allowed regions."
  management_group_id  = azurerm_management_group.lz.id
  policy_definition_id = data.azurerm_policy_definition.allowed_locations.id
  enforce              = true

  parameters = jsonencode({
    listOfAllowedLocations = { value = local.allowed_regions }
    effect                 = { value = "Deny" }
  })
}

resource "azurerm_management_group_policy_assignment" "allowed_regions_for_rg" {
  name                 = "allowed-rg-regions"
  display_name         = "Allowed regions for resource groups"
  description          = "Restricts resource group creation to allowed regions."
  management_group_id  = azurerm_management_group.lz.id
  policy_definition_id = data.azurerm_policy_definition.allowed_rg_regions.id
  enforce              = false

  parameters = jsonencode({
    listOfAllowedLocations = { value = local.allowed_regions }
    effect                 = { value = "Deny" }
  })
}

resource "azurerm_management_group_policy_assignment" "require_rg_environment_tag" {
  name                 = "require-rg-env-tag"
  display_name         = "Require environment tag on resource groups"
  description          = "Every resource group must have an environment tag."
  management_group_id  = azurerm_management_group.lz.id
  policy_definition_id = data.azurerm_policy_definition.require_tags_on_rg.id
  enforce              = false

  parameters = jsonencode({
    tagName = { value = "environment" }
  })
}

resource "azurerm_management_group_policy_assignment" "storage_account_public_access_disabled" {
  name                 = "deny-storage-public"
  display_name         = "Storage account public access should be disallowed"
  description          = "Disallows public access to storage accounts."
  management_group_id  = azurerm_management_group.lz.id
  policy_definition_id = data.azurerm_policy_definition.storage_account_public_access_disabled.id
  enforce              = true
  parameters = jsonencode({
    effect = { value = "Deny" }
  })

}
