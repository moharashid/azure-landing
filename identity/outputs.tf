output "group_object_ids" {
  description = "Object IDs of the platform's Entra ID groups, read by platform/."
  value = {
    platform_admins = azuread_group.platform_admins.object_id
    readers         = azuread_group.readers.object_id
    team_a_devs     = azuread_group.team_a_devs.object_id
    team_b_devs     = azuread_group.team_b_devs.object_id
  }
}