output "resource_group_name" {
  description = "Deployed resource group name"
  value       = module.resource_group.name
}

output "frontend_webapp_name" {
  description = "Frontend Web App name"
  value       = module.web_app.name
}

output "frontend_default_hostname" {
  description = "Frontend Web App hostname"
  value       = module.web_app.default_hostname
}

output "frontend_url" {
  description = "Public HTTPS URL of the frontend"
  value       = "https://${module.web_app.default_hostname}"
}

output "function_app_name" {
  description = "Backend Function App name"
  value       = module.function_app.name
}

output "function_default_hostname" {
  description = "Function App hostname"
  value       = module.function_app.default_hostname
}

output "function_private_endpoint_ip" {
  description = "Private IP of the Function App private endpoint"
  value       = module.function_app.private_endpoint_ip
}

output "sql_server_fqdn" {
  description = "Azure SQL server FQDN"
  value       = module.sql_database.server_fqdn
}

output "sql_database_name" {
  description = "Azure SQL database name"
  value       = module.sql_database.database_name
}

output "sql_private_endpoint_ip" {
  description = "Private IP of the SQL private endpoint"
  value       = module.sql_database.private_endpoint_ip
}

output "vpn_gateway_public_ip" {
  description = "Public IP of the Hub VPN Gateway"
  value       = module.vpn_gateway.public_ip
}

output "vpn_gateway_name" {
  description = "Hub VPN Gateway name"
  value       = module.vpn_gateway.name
}

output "peering_names" {
  description = "Hub-spoke peering names (no spoke-to-spoke)"
  value       = module.vnet_peering.peering_names
}

output "hub_vnet_name" {
  description = "Hub VNet name"
  value       = module.hub_network.vnet_name
}

output "frontend_vnet_name" {
  description = "Frontend spoke VNet name"
  value       = module.frontend_spoke.vnet_name
}

output "backend_vnet_name" {
  description = "Backend spoke VNet name"
  value       = module.backend_spoke.vnet_name
}
