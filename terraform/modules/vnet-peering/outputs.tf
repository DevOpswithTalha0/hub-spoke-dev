output "peering_names" {
  description = "Names of the four hub-spoke peering connections (no spoke-to-spoke)"
  value = [
    azurerm_virtual_network_peering.hub_to_frontend.name,
    azurerm_virtual_network_peering.frontend_to_hub.name,
    azurerm_virtual_network_peering.hub_to_backend.name,
    azurerm_virtual_network_peering.backend_to_hub.name,
  ]
}
