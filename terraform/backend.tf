# Local backend by default (state file on disk).
# For production teams, switch to Azure Storage:
#
# terraform {
#   backend "azurerm" {
#     resource_group_name  = "rg-tfstate"
#     storage_account_name = "sttfstateXXXX"
#     container_name       = "tfstate"
#     key                  = "hubspoke.tfstate"
#   }
# }

terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}
