resource "azurerm_public_ip" "vpn" {
  name                = "${var.name}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  # Required for AZ VPN Gateway SKUs (VpnGw1AZ, etc.)
  zones = ["1", "2", "3"]
  tags  = var.tags
}

resource "azurerm_virtual_network_gateway" "vpn" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name

  type       = "Vpn"
  vpn_type   = "RouteBased"
  sku        = var.sku
  generation = var.generation

  active_active = false
  enable_bgp    = false

  ip_configuration {
    name                          = "vnetGatewayConfig"
    public_ip_address_id          = azurerm_public_ip.vpn.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = var.gateway_subnet_id
  }

  tags = var.tags
}
