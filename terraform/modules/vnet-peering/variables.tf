variable "resource_group_name" {
  description = "Resource group that hosts the VNets being peered"
  type        = string
}

variable "hub_vnet_name" {
  description = "Hub VNet name"
  type        = string
}

variable "hub_vnet_id" {
  description = "Hub VNet ID"
  type        = string
}

variable "frontend_vnet_name" {
  description = "Frontend spoke VNet name"
  type        = string
}

variable "frontend_vnet_id" {
  description = "Frontend spoke VNet ID"
  type        = string
}

variable "backend_vnet_name" {
  description = "Backend spoke VNet name"
  type        = string
}

variable "backend_vnet_id" {
  description = "Backend spoke VNet ID"
  type        = string
}
