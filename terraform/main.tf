locals {
  default_tags = merge(
    {
      project     = var.project_name
      environment = var.environment
      managed_by  = "terraform"
    },
    var.tags
  )
}

module "resource_group" {
  source   = "./modules/resource-group"
  name     = var.resource_group_name
  location = var.location
  tags     = local.default_tags
}

module "hub_network" {
  source              = "./modules/hub-network"
  name                = "vnet-hub"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  address_space       = [var.hub_vnet_cidr]
  gateway_subnet_cidr = var.hub_gateway_subnet_cidr
  shared_subnet_cidr  = var.hub_shared_subnet_cidr
  tags                = local.default_tags
}

module "vpn_gateway" {
  source              = "./modules/vpn-gateway"
  name                = "vgw-hub"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  gateway_subnet_id   = module.hub_network.gateway_subnet_id
  sku                 = var.vpn_gateway_sku
  generation          = var.vpn_gateway_generation
  tags                = local.default_tags
}

module "frontend_spoke" {
  source              = "./modules/frontend-spoke"
  name                = "vnet-frontend"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  address_space       = [var.frontend_vnet_cidr]
  app_subnet_cidr     = var.frontend_app_subnet_cidr
  pe_subnet_cidr      = var.frontend_pe_subnet_cidr
  tags                = local.default_tags
}

module "backend_spoke" {
  source              = "./modules/backend-spoke"
  name                = "vnet-backend"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  address_space       = [var.backend_vnet_cidr]
  func_subnet_cidr    = var.backend_func_subnet_cidr
  pe_subnet_cidr      = var.backend_pe_subnet_cidr
  tags                = local.default_tags
}

# VPN Gateway must exist before spokes can use_remote_gateways = true
module "vnet_peering" {
  source              = "./modules/vnet-peering"
  resource_group_name = module.resource_group.name
  hub_vnet_name       = module.hub_network.vnet_name
  hub_vnet_id         = module.hub_network.vnet_id
  frontend_vnet_name  = module.frontend_spoke.vnet_name
  frontend_vnet_id    = module.frontend_spoke.vnet_id
  backend_vnet_name   = module.backend_spoke.vnet_name
  backend_vnet_id     = module.backend_spoke.vnet_id

  depends_on = [module.vpn_gateway]
}

module "private_dns" {
  source              = "./modules/private-dns"
  resource_group_name = module.resource_group.name
  hub_vnet_id         = module.hub_network.vnet_id
  frontend_vnet_id    = module.frontend_spoke.vnet_id
  backend_vnet_id     = module.backend_spoke.vnet_id
  tags                = local.default_tags
}

module "monitoring" {
  source              = "./modules/monitoring"
  name                = var.project_name
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  tags                = local.default_tags
}

# One Linux plan shared by Web App + Function App (reduces App Service quota need to 1)
resource "azurerm_service_plan" "shared" {
  name                = "asp-${var.project_name}-shared"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  os_type             = "Linux"
  sku_name            = var.app_service_sku
  tags                = local.default_tags
}

module "sql_database" {
  source                     = "./modules/sql-database"
  server_name                = var.sql_server_name
  database_name              = var.sql_database_name
  location                   = module.resource_group.location
  resource_group_name        = module.resource_group.name
  admin_login                = var.sql_admin_login
  admin_password             = var.sql_admin_password
  sku_name                   = var.sql_sku_name
  private_endpoint_subnet_id = module.backend_spoke.pe_subnet_id
  private_dns_zone_ids       = [module.private_dns.sql_zone_id]
  tags                       = local.default_tags
}

module "function_app" {
  source              = "./modules/function-app"
  name                = var.function_app_name
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  service_plan_id     = azurerm_service_plan.shared.id
  func_subnet_id      = module.backend_spoke.func_subnet_id
  # Hub shared subnet: Frontend reaches Function PE via Hub peering (no spoke-spoke)
  private_endpoint_subnet_id     = module.hub_network.shared_subnet_id
  private_dns_zone_ids           = [module.private_dns.sites_zone_id]
  sql_connection_string          = module.sql_database.connection_string
  app_insights_connection_string = module.monitoring.application_insights_connection_string
  app_insights_key               = module.monitoring.application_insights_instrumentation_key
  resource_group_name_setting    = module.resource_group.name
  tags                           = local.default_tags
}

module "web_app" {
  source                         = "./modules/web-app"
  name                           = var.web_app_name
  location                       = module.resource_group.location
  resource_group_name            = module.resource_group.name
  service_plan_id                = azurerm_service_plan.shared.id
  always_on                      = var.app_service_sku != "F1" && var.app_service_sku != "D1"
  subnet_id                      = module.frontend_spoke.app_subnet_id
  backend_api_base_url           = "https://${module.function_app.default_hostname}/api"
  app_insights_connection_string = module.monitoring.application_insights_connection_string
  app_insights_key               = module.monitoring.application_insights_instrumentation_key
  tags                           = local.default_tags
}

resource "azurerm_monitor_diagnostic_setting" "web" {
  name                       = "diag-webapp"
  target_resource_id         = module.web_app.id
  log_analytics_workspace_id = module.monitoring.log_analytics_workspace_id

  enabled_log {
    category = "AppServiceHTTPLogs"
  }

  enabled_log {
    category = "AppServiceConsoleLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

resource "azurerm_monitor_diagnostic_setting" "function" {
  name                       = "diag-function"
  target_resource_id         = module.function_app.id
  log_analytics_workspace_id = module.monitoring.log_analytics_workspace_id

  enabled_log {
    category = "FunctionAppLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}
