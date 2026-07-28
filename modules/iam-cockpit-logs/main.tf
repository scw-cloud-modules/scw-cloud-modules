# IAM Module for Scaleway Cockpit Logs Access
# This module creates an IAM application with scoped API key for Cockpit logs access

# Create IAM application for Cockpit logs access
resource "scaleway_iam_application" "cockpit_logs" {
  name        = var.application_name
  description = var.application_description
  tags        = [for k, v in var.tags : "${k}=${v}"]
}

# Create IAM policy for Cockpit logs read access with rules
resource "scaleway_iam_policy" "cockpit_logs" {
  name        = var.policy_name
  description = var.policy_description

  # Scope the policy to specific projects
  dynamic "scope" {
    for_each = var.project_ids
    content {
      project_id = scope.value
    }
  }

  # Rules for Cockpit logs read access
  dynamic "rule" {
    for_each = var.cockpit_permission_sets
    content {
      permission_set_names = rule.value
    }
  }
}

# Create API key for the application
resource "scaleway_iam_api_key" "cockpit_logs" {
  application_id   = scaleway_iam_application.cockpit_logs.id
  description      = var.api_key_description
  default_project_id = var.default_project_id

  # Optional: Set expiration
  expires_at = var.api_key_expires_at

  depends_on = [
    scaleway_iam_policy.cockpit_logs
  ]
}