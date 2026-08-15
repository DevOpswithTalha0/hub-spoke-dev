resource "azurerm_linux_web_app" "frontend" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = var.service_plan_id
  https_only          = true
  tags                = var.tags

  site_config {
    always_on                               = var.always_on
    ftps_state                              = "Disabled"
    minimum_tls_version                     = "1.2"
    vnet_route_all_enabled                  = true
    container_registry_use_managed_identity = false

    application_stack {
      node_version = "20-lts"
    }

    app_command_line = "node server.js"
  }

  app_settings = {
    BACKEND_API_BASE_URL                  = var.backend_api_base_url
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
    APPINSIGHTS_INSTRUMENTATIONKEY        = var.app_insights_key
    WEBSITE_NODE_DEFAULT_VERSION          = "~20"
    SCM_DO_BUILD_DURING_DEPLOYMENT        = "false"
    ENABLE_ORYX_BUILD                     = "false"
    PORT                                  = "8080"
    WEBSITES_PORT                         = "8080"
    HOSTNAME                              = "0.0.0.0"
  }

  virtual_network_subnet_id = var.subnet_id

  logs {
    detailed_error_messages = true
    failed_request_tracing  = true

    http_logs {
      file_system {
        retention_in_days = 7
        retention_in_mb   = 35
      }
    }
  }
}
