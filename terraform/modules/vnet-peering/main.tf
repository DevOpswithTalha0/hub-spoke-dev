# Hub <-> Frontend (both directions). NO spoke-to-spoke peering.
resource "azurerm_virtual_network_peering" "hub_to_frontend" {
  name                         = "peer-hub-to-frontend"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = var.hub_vnet_name
  remote_virtual_network_id    = var.frontend_vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true
  use_remote_gateways          = false
}

resource "azurerm_virtual_network_peering" "frontend_to_hub" {
  name                         = "peer-frontend-to-hub"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = var.frontend_vnet_name
  remote_virtual_network_id    = var.hub_vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = true

  depends_on = [azurerm_virtual_network_peering.hub_to_frontend]
}

# Hub <-> Backend (both directions)
resource "azurerm_virtual_network_peering" "hub_to_backend" {
  name                         = "peer-hub-to-backend"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = var.hub_vnet_name
  remote_virtual_network_id    = var.backend_vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true
  use_remote_gateways          = false
}

resource "azurerm_virtual_network_peering" "backend_to_hub" {
  name                         = "peer-backend-to-hub"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = var.backend_vnet_name
  remote_virtual_network_id    = var.hub_vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = true

  depends_on = [azurerm_virtual_network_peering.hub_to_backend]
}
