output "vnet_id" {
  description = "Frontend spoke VNet ID"
  value       = azurerm_virtual_network.frontend.id
}

output "vnet_name" {
  description = "Frontend spoke VNet name"
  value       = azurerm_virtual_network.frontend.name
}

output "app_subnet_id" {
  description = "Frontend App Service integration subnet ID"
  value       = azurerm_subnet.app.id
}

output "pe_subnet_id" {
  description = "Frontend private endpoint subnet ID"
  value       = azurerm_subnet.pe.id
}
