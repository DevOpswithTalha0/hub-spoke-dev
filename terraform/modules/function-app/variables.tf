variable "name" {
  description = "Linux Function App name (must be globally unique)"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that hosts the Function App"
  type        = string
}

variable "service_plan_id" {
  description = "Existing Linux App Service Plan ID (shared with Web App to reduce quota usage)"
  type        = string
}

variable "func_subnet_id" {
  description = "Backend Function VNet integration subnet ID"
  type        = string
}

variable "private_endpoint_subnet_id" {
  description = "Subnet for Function App private endpoint (Hub shared — reachable from Frontend via Hub peering)"
  type        = string
}

variable "private_dns_zone_ids" {
  description = "Private DNS zone IDs for privatelink.azurewebsites.net"
  type        = list(string)
}

variable "sql_connection_string" {
  description = "ODBC connection string for Azure SQL"
  type        = string
  sensitive   = true
}

variable "app_insights_connection_string" {
  description = "Application Insights connection string"
  type        = string
  sensitive   = true
}

variable "app_insights_key" {
  description = "Application Insights instrumentation key"
  type        = string
  sensitive   = true
  default     = ""
}

variable "resource_group_name_setting" {
  description = "Resource group name exposed to the Function App as an app setting"
  type        = string
}

variable "tags" {
  description = "Tags applied to Function App resources"
  type        = map(string)
  default     = {}
}
