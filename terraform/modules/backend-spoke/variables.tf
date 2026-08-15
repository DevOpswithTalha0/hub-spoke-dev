variable "name" {
  description = "Backend spoke VNet name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that hosts the backend spoke"
  type        = string
}

variable "address_space" {
  description = "Backend VNet address space"
  type        = list(string)
}

variable "func_subnet_cidr" {
  description = "CIDR for the Function App VNet integration subnet"
  type        = string
}

variable "pe_subnet_cidr" {
  description = "CIDR for the backend private endpoint subnet"
  type        = string
}

variable "tags" {
  description = "Tags applied to backend spoke resources"
  type        = map(string)
  default     = {}
}
