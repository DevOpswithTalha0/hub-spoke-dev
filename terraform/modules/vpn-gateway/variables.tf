variable "name" {
  description = "VPN Gateway name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that hosts the VPN Gateway"
  type        = string
}

variable "gateway_subnet_id" {
  description = "Hub GatewaySubnet ID"
  type        = string
}

variable "sku" {
  description = "VPN Gateway SKU. Use AZ SKUs (VpnGw1AZ) on new subscriptions"
  type        = string
}

variable "generation" {
  description = "VPN Gateway generation (Generation1 or Generation2)"
  type        = string
}

variable "tags" {
  description = "Tags applied to VPN Gateway resources"
  type        = map(string)
  default     = {}
}
