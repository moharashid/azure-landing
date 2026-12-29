terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "sttfstate7j8cwa"
    container_name       = "tfstate-bootstrap"
    key                  = "identity.tfstate"
    use_azuread_auth     = true
  }
}