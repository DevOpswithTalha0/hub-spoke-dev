output "vnet_id" {
  description = "Hub VNet ID"
  value       = azurerm_virtual_network.hub.id
}

output "vnet_name" {
  description = "Hub VNet name"
  value       = azurerm_virtual_network.hub.name
}

output "gateway_subnet_id" {
  description = "GatewaySubnet ID used by the VPN Gateway"
  value       = azurerm_subnet.gateway.id
}

output "shared_subnet_id" {
  description = "Hub shared subnet ID (private endpoints)"
  value       = azurerm_subnet.shared.id
}
