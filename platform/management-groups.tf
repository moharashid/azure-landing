data "azurerm_client_config" "current" {}
data "azurerm_subscription" "current" {}
data "azurerm_user_assigned_identity" "tf_plan" {
  name                = "id-tf-plan"
  resource_group_name = "rg-tfstate"
}

data "azurerm_user_assigned_identity" "tf_apply" {
  name                = "id-tf-apply"
  resource_group_name = "rg-tfstate"
}

locals {
  tenant_root_id = "/providers/Microsoft.Management/managementGroups/${data.azurerm_client_config.current.tenant_id}"
}

resource "azurerm_management_group" "lz" {
  name                       = "lz"
  display_name               = "Landing Zone"
  parent_management_group_id = local.tenant_root_id
}

resource "azurerm_management_group" "platform" {
  name                       = "lz-platform"
  display_name               = "Platform"
  parent_management_group_id = azurerm_management_group.lz.id
}

resource "azurerm_management_group" "landing_zones" {
  name                       = "lz-landing-zones"
  display_name               = "Landing Zones"
  parent_management_group_id = azurerm_management_group.lz.id
}

resource "azurerm_management_group" "corp" {
  name                       = "lz-corp"
  display_name               = "Corp"
  parent_management_group_id = azurerm_management_group.landing_zones.id
}

resource "azurerm_management_group" "online" {
  name                       = "lz-online"
  display_name               = "Online"
  parent_management_group_id = azurerm_management_group.landing_zones.id
}

resource "azurerm_management_group" "sandbox" {
  name                       = "lz-sandbox"
  display_name               = "Sandbox"
  parent_management_group_id = azurerm_management_group.lz.id
}

resource "azurerm_management_group" "decommissioned" {
  name                       = "lz-decommissioned"
  display_name               = "Decommissioned"
  parent_management_group_id = azurerm_management_group.lz.id
}

resource "azurerm_management_group" "management" {
  name                       = "lz-management"
  display_name               = "Management"
  parent_management_group_id = azurerm_management_group.platform.id
}

resource "azurerm_management_group" "connectivity" {
  name                       = "lz-connectivity"
  display_name               = "Connectivity"
  parent_management_group_id = azurerm_management_group.platform.id
}

resource "azurerm_management_group_subscription_association" "corp" {
  management_group_id = azurerm_management_group.corp.id
  subscription_id     = data.azurerm_subscription.current.id
}

resource "azurerm_role_assignment" "tf_plan_lz_reader" {
  scope                = azurerm_management_group.lz.id
  role_definition_name = "Reader"
  principal_id         = data.azurerm_user_assigned_identity.tf_plan.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "tf_apply_mg_contributor" {
  scope                = azurerm_management_group.lz.id
  role_definition_name = "Management Group Contributor"
  principal_id         = data.azurerm_user_assigned_identity.tf_apply.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "tf_apply_lz_policy_contributor" {
  scope                = azurerm_management_group.lz.id
  role_definition_name = "Resource Policy Contributor"
  principal_id         = data.azurerm_user_assigned_identity.tf_apply.principal_id
  principal_type       = "ServicePrincipal"
}

