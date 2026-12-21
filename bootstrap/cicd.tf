locals {
  github_owner    = var.github_owner
  github_owner_id = var.github_owner_id
  github_repo     = var.github_repo
  github_repo_id  = var.github_repo_id

  github_subject_prefix = "repo:${local.github_owner}@${local.github_owner_id}/${local.github_repo}@${local.github_repo_id}"
}

data "azurerm_subscription" "current" {}


resource "azurerm_user_assigned_identity" "tf_plan" {
  name                = "id-tf-plan"
  resource_group_name = azurerm_resource_group.tfstate.name
  location            = azurerm_resource_group.tfstate.location
  tags                = local.tags
}

resource "azurerm_user_assigned_identity" "tf_apply" {
  name                = "id-tf-apply"
  resource_group_name = azurerm_resource_group.tfstate.name
  location            = azurerm_resource_group.tfstate.location
  tags                = local.tags
}

resource "azurerm_federated_identity_credential" "tf_plan_pull_request" {
  name                      = "github-pull-request"
  user_assigned_identity_id = azurerm_user_assigned_identity.tf_plan.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "${local.github_subject_prefix}:pull_request"
}

resource "azurerm_federated_identity_credential" "tf_apply_production" {
  name                      = "github-environment-production"
  user_assigned_identity_id = azurerm_user_assigned_identity.tf_apply.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "${local.github_subject_prefix}:environment:production"
}

resource "azurerm_role_assignment" "tf_plan_reader" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.tf_plan.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "tf_plan_state" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.tf_plan.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "tf_apply_contributor" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.tf_apply.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "tf_apply_rbac_admin" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = azurerm_user_assigned_identity.tf_apply.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "tf_apply_state" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.tf_apply.principal_id
  principal_type       = "ServicePrincipal"
}