variable "server_name" {
  description = "Globally unique Azure SQL server name"
  type        = string
}

variable "database_name" {
  description = "Azure SQL database name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that hosts SQL"
  type        = string
}

variable "admin_login" {
  description = "SQL administrator login"
  type        = string
}

variable "admin_password" {
  description = "SQL administrator password"
  type        = string
  sensitive   = true
}

variable "sku_name" {
  description = "SQL database SKU (for example Basic or S0)"
  type        = string
}

variable "private_endpoint_subnet_id" {
  description = "Subnet ID for the SQL private endpoint"
  type        = string
}

variable "private_dns_zone_ids" {
  description = "Private DNS zone IDs for privatelink.database.windows.net"
  type        = list(string)
}

variable "tags" {
  description = "Tags applied to SQL resources"
  type        = map(string)
  default     = {}
}
