output "id" {
  description = "Function App resource ID"
  value       = azurerm_linux_function_app.this.id
}

output "name" {
  description = "Function App name"
  value       = azurerm_linux_function_app.this.name
}

output "default_hostname" {
  description = "Default Azure hostname for the Function App"
  value       = azurerm_linux_function_app.this.default_hostname
}

output "private_endpoint_id" {
  description = "Function App private endpoint ID"
  value       = azurerm_private_endpoint.function.id
}

output "private_endpoint_ip" {
  description = "Private IP of the Function App private endpoint"
  value       = try(azurerm_private_endpoint.function.private_service_connection[0].private_ip_address, null)
}

output "storage_account_name" {
  description = "Storage account used by the Function App"
  value       = azurerm_storage_account.func.name
}

output "principal_id" {
  description = "System-assigned managed identity principal ID"
  value       = azurerm_linux_function_app.this.identity[0].principal_id
}
