variable "resource_group_name" {
  description = "Resource group that hosts the private DNS zones"
  type        = string
}

variable "hub_vnet_id" {
  description = "Hub VNet ID to link to private DNS zones"
  type        = string
}

variable "frontend_vnet_id" {
  description = "Frontend spoke VNet ID to link to private DNS zones"
  type        = string
}

variable "backend_vnet_id" {
  description = "Backend spoke VNet ID to link to private DNS zones"
  type        = string
}

variable "tags" {
  description = "Tags applied to private DNS resources"
  type        = map(string)
  default     = {}
}
