output "vnet_id" {
  description = "Backend spoke VNet ID"
  value       = azurerm_virtual_network.backend.id
}

output "vnet_name" {
  description = "Backend spoke VNet name"
  value       = azurerm_virtual_network.backend.name
}

output "func_subnet_id" {
  description = "Function App VNet integration subnet ID"
  value       = azurerm_subnet.func.id
}

output "pe_subnet_id" {
  description = "Backend private endpoint subnet ID"
  value       = azurerm_subnet.pe.id
}
