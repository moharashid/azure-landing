output "storage_account_name" {
  value = azurerm_storage_account.tfstate.name
}

output "tf_plan_client_id" {
  value = azurerm_user_assigned_identity.tf_plan.client_id
}