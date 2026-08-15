variable "name" {
  description = "Hub virtual network name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that hosts the hub VNet"
  type        = string
}

variable "address_space" {
  description = "Hub VNet address space"
  type        = list(string)
}

variable "gateway_subnet_cidr" {
  description = "CIDR for GatewaySubnet (required name for VPN Gateway)"
  type        = string
}

variable "shared_subnet_cidr" {
  description = "CIDR for hub shared subnet (private endpoints)"
  type        = string
}

variable "tags" {
  description = "Tags applied to hub network resources"
  type        = map(string)
  default     = {}
}
