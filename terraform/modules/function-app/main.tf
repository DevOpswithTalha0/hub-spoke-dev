resource "random_string" "sa" {
  length  = 6
  upper   = false
  special = false
}

locals {
  # Storage account names: 3-24 chars, lowercase alphanumeric only
  sa_prefix = substr(replace(lower(var.name), "-", ""), 0, 14)
}

resource "azurerm_storage_account" "func" {
  name                            = "st${local.sa_prefix}${random_string.sa.result}"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = true
  tags                            = var.tags

  blob_properties {
    delete_retention_policy {
      days = 7
    }
  }
}

resource "azurerm_linux_function_app" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = var.service_plan_id

  storage_account_name       = azurerm_storage_account.func.name
  storage_account_access_key = azurerm_storage_account.func.primary_access_key

  https_only                    = true
  public_network_access_enabled = false
  virtual_network_subnet_id     = var.func_subnet_id
  functions_extension_version   = "~4"
  tags                          = var.tags

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on                              = true
    ftps_state                             = "Disabled"
    minimum_tls_version                    = "1.2"
    vnet_route_all_enabled                 = true
    application_insights_connection_string = var.app_insights_connection_string
    application_insights_key               = var.app_insights_key

    application_stack {
      python_version = "3.11"
    }

    cors {
      allowed_origins = ["*"]
    }
  }

  app_settings = {
    FUNCTIONS_WORKER_RUNTIME              = "python"
    AzureWebJobsFeatureFlags              = "EnableWorkerIndexing"
    SCM_DO_BUILD_DURING_DEPLOYMENT        = "false"
    ENABLE_ORYX_BUILD                     = "false"
    SQL_CONNECTION_STRING                 = var.sql_connection_string
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
    APPINSIGHTS_INSTRUMENTATIONKEY        = var.app_insights_key
    APP_NAME                              = var.name
    RESOURCE_GROUP                        = var.resource_group_name_setting
  }
}

resource "azurerm_private_endpoint" "function" {
  name                = "pe-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${var.name}"
    private_connection_resource_id = azurerm_linux_function_app.this.id
    is_manual_connection           = false
    subresource_names              = ["sites"]
  }

  private_dns_zone_group {
    name                 = "pdzg-sites"
    private_dns_zone_ids = var.private_dns_zone_ids
  }
}
