output "server_id" {
  description = "Azure SQL server ID"
  value       = azurerm_mssql_server.this.id
}

output "server_fqdn" {
  description = "Fully qualified domain name of the SQL server"
  value       = azurerm_mssql_server.this.fully_qualified_domain_name
}

output "database_name" {
  description = "SQL database name"
  value       = azurerm_mssql_database.this.name
}

output "connection_string" {
  description = "ODBC connection string used by the Function App"
  value       = local.sql_connection_string
  sensitive   = true
}

output "private_endpoint_ip" {
  description = "Private IP of the SQL private endpoint"
  value       = try(azurerm_private_endpoint.sql.private_service_connection[0].private_ip_address, null)
}
