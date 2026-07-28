# Variables for IAM Cockpit Logs Module

# ==============================================================================
# Application Configuration
# ==============================================================================

variable "application_name" {
  type        = string
  description = "Name of the IAM application to create"
  default     = "cockpit-logs-access"
}

variable "application_description" {
  type        = string
  description = "Description of the IAM application"
  default     = "Application for Scaleway Cockpit logs access"
}

variable "editor" {
  type        = string
  description = "Editor of the application (your organization name)"
  default     = ""
}

# ==============================================================================
# Policy Configuration
# ==============================================================================

variable "policy_name" {
  type        = string
  description = "Name of the IAM policy to create"
  default     = "cockpit-logs-read-only"
}

variable "policy_description" {
  type        = string
  description = "Description of the IAM policy"
  default     = "Read-only access to Scaleway Cockpit logs"
}

variable "use_custom_policy" {
  type        = bool
  description = "Use custom policy with explicit rules instead of managed policy"
  default     = false
}

# ==============================================================================
# Project Scope
# ==============================================================================

variable "project_ids" {
  type        = list(string)
  description = "List of project IDs to scope the policy to"
  default     = []
}

variable "default_project_id" {
  type        = string
  description = "Default project ID for the API key"
  nullable    = true
  default     = null
}

# ==============================================================================
# API Key Configuration
# ==============================================================================

variable "api_key_description" {
  type        = string
  description = "Description for the API key"
  default     = "API key for Cockpit logs access"
}

variable "api_key_expires_at" {
  type        = string
  description = "Expiration date for the API key (RFC3339 format)"
  default     = null
}

# ==============================================================================
# Tags
# ==============================================================================

variable "tags" {
  type        = map(string)
  description = "Tags to apply to the IAM resources"
  default     = {}
}