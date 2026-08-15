variable "name" {
  description = "Frontend spoke VNet name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that hosts the frontend spoke"
  type        = string
}

variable "address_space" {
  description = "Frontend VNet address space"
  type        = list(string)
}

variable "app_subnet_cidr" {
  description = "CIDR for the App Service VNet integration subnet"
  type        = string
}

variable "pe_subnet_cidr" {
  description = "CIDR for the frontend private endpoint subnet"
  type        = string
}

variable "tags" {
  description = "Tags applied to frontend spoke resources"
  type        = map(string)
  default     = {}
}
