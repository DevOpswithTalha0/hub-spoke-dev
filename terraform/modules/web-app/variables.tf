variable "name" {
  description = "Linux Web App name (must be globally unique)"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that hosts the Web App"
  type        = string
}

variable "service_plan_id" {
  description = "Existing Linux App Service Plan ID"
  type        = string
}

variable "always_on" {
  description = "Keep the Web App always on (false for F1/D1 SKUs)"
  type        = bool
  default     = true
}

variable "subnet_id" {
  description = "Frontend app subnet for VNet integration"
  type        = string
}

variable "backend_api_base_url" {
  description = "Function App API base URL used by Next.js server routes"
  type        = string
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

variable "tags" {
  description = "Tags applied to the Web App"
  type        = map(string)
  default     = {}
}
