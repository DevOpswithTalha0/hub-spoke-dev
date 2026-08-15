output "sites_zone_id" {
  description = "Private DNS zone ID for privatelink.azurewebsites.net"
  value       = azurerm_private_dns_zone.sites.id
}

output "sql_zone_id" {
  description = "Private DNS zone ID for privatelink.database.windows.net"
  value       = azurerm_private_dns_zone.sql.id
}

output "sites_zone_name" {
  description = "Private DNS zone name for App Service / Function App"
  value       = azurerm_private_dns_zone.sites.name
}

output "sql_zone_name" {
  description = "Private DNS zone name for Azure SQL"
  value       = azurerm_private_dns_zone.sql.name
}
