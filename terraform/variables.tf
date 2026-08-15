variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "centralus"
}

variable "environment" {
  description = "Environment tag value"
  type        = string
  default     = "prod"
}

variable "project_name" {
  description = "Short project name used in tags and naming"
  type        = string
  default     = "hubspoke"
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
  default     = "rg-hubspoke-prod"
}

variable "hub_vnet_cidr" {
  description = "Hub VNet CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "hub_gateway_subnet_cidr" {
  description = "Hub GatewaySubnet CIDR"
  type        = string
  default     = "10.0.0.0/27"
}

variable "hub_shared_subnet_cidr" {
  description = "Hub shared subnet CIDR (private endpoints)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "frontend_vnet_cidr" {
  description = "Frontend spoke VNet CIDR"
  type        = string
  default     = "10.1.0.0/16"
}

variable "frontend_app_subnet_cidr" {
  description = "Frontend App Service integration subnet CIDR"
  type        = string
  default     = "10.1.1.0/24"
}

variable "frontend_pe_subnet_cidr" {
  description = "Frontend private endpoint subnet CIDR"
  type        = string
  default     = "10.1.2.0/24"
}

variable "backend_vnet_cidr" {
  description = "Backend spoke VNet CIDR"
  type        = string
  default     = "10.2.0.0/16"
}

variable "backend_func_subnet_cidr" {
  description = "Function App integration subnet CIDR"
  type        = string
  default     = "10.2.1.0/24"
}

variable "backend_pe_subnet_cidr" {
  description = "Backend private endpoint subnet CIDR"
  type        = string
  default     = "10.2.2.0/24"
}

variable "vpn_gateway_sku" {
  description = "VPN Gateway SKU — use AZ SKUs only (VpnGw1AZ). Non-AZ VpnGw1 is blocked on new subscriptions."
  type        = string
  default     = "VpnGw1AZ"
}

variable "vpn_gateway_generation" {
  description = "VPN Gateway generation (Generation1 or Generation2)"
  type        = string
  default     = "Generation1"
}

variable "app_service_sku" {
  description = "Shared Linux App Service Plan SKU for Next.js Web App + Function App (B1 needs App Service quota)"
  type        = string
  default     = "B1"
}

variable "function_app_sku" {
  description = "Deprecated: Function App now shares app_service_sku plan. Kept for compatibility."
  type        = string
  default     = "B1"
}

variable "web_app_name" {
  description = "Globally unique Next.js Web App name"
  type        = string
  default     = "app-hubspoke-frontend"
}

variable "function_app_name" {
  description = "Globally unique Python Function App name"
  type        = string
  default     = "func-hubspoke-backend"
}

variable "sql_server_name" {
  description = "Globally unique SQL server name"
  type        = string
  default     = "sql-hubspoke-prod"
}

variable "sql_database_name" {
  description = "Azure SQL database name"
  type        = string
  default     = "sqldb-hubspoke"
}

variable "sql_admin_login" {
  description = "SQL administrator login"
  type        = string
  default     = "sqladminuser"
}

variable "sql_admin_password" {
  description = "SQL admin password — set in terraform.tfvars (never commit)"
  type        = string
  sensitive   = true
}

variable "sql_sku_name" {
  description = "Azure SQL database SKU (for example Basic or S0)"
  type        = string
  default     = "Basic"
}

variable "tags" {
  description = "Additional tags merged with defaults"
  type        = map(string)
  default     = {}
}
