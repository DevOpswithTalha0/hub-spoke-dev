output "id" {
  description = "Web App resource ID"
  value       = azurerm_linux_web_app.frontend.id
}

output "name" {
  description = "Web App name"
  value       = azurerm_linux_web_app.frontend.name
}

output "default_hostname" {
  description = "Default Azure hostname for the Web App"
  value       = azurerm_linux_web_app.frontend.default_hostname
}

output "principal_id" {
  description = "Managed identity principal ID if assigned"
  value       = try(azurerm_linux_web_app.frontend.identity[0].principal_id, null)
}

output "outbound_ip_addresses" {
  description = "Outbound IP addresses of the Web App"
  value       = azurerm_linux_web_app.frontend.outbound_ip_addresses
}
