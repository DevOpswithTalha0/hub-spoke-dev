output "id" {
  description = "VPN Gateway ID"
  value       = azurerm_virtual_network_gateway.vpn.id
}

output "name" {
  description = "VPN Gateway name"
  value       = azurerm_virtual_network_gateway.vpn.name
}

output "public_ip" {
  description = "Public IP address of the VPN Gateway"
  value       = azurerm_public_ip.vpn.ip_address
}

output "public_ip_id" {
  description = "Public IP resource ID"
  value       = azurerm_public_ip.vpn.id
}
