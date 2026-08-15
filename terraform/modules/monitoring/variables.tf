variable "name" {
  description = "Short name used for Log Analytics and Application Insights"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that hosts monitoring resources"
  type        = string
}

variable "tags" {
  description = "Tags applied to monitoring resources"
  type        = map(string)
  default     = {}
}
