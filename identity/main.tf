data "azuread_user" "members" {
  for_each            = toset(flatten(values(var.group_members)))
  user_principal_name = each.value
}

resource "azuread_group" "team_a_devs" {
  display_name            = "grp-team-a-devs"
  description             = "Developers on Team A. Contributor on Team A's non-production resource group."
  security_enabled        = true
  prevent_duplicate_names = true

  members = [for upn in var.group_members["team_a_devs"] : data.azuread_user.members[upn].object_id]
}

resource "azuread_group" "readers" {
  display_name            = "grp-readers"
  description             = "Read-only access to the platform subscription."
  security_enabled        = true
  prevent_duplicate_names = true

  members = [for upn in var.group_members["readers"] : data.azuread_user.members[upn].object_id]
}

resource "azuread_group" "team_b_devs" {
  display_name            = "grp-team-b-devs"
  description             = "Developers on Team B. Contributor on Team B's non-production resource group."
  security_enabled        = true
  prevent_duplicate_names = true

  members = [for upn in var.group_members["team_b_devs"] : data.azuread_user.members[upn].object_id]
}

resource "azuread_group" "platform_admins" {
  display_name            = "grp-platform-admins"
  description             = "Platform administrators. Owner on the subscription; manages management groups and policy."
  security_enabled        = true
  prevent_duplicate_names = true

  members = [for upn in var.group_members["platform_admins"] : data.azuread_user.members[upn].object_id]
}