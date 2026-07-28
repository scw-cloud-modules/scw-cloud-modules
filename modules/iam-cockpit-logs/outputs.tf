# Outputs for IAM Cockpit Logs Module

output "application_id" {
  value       = scaleway_iam_application.cockpit_logs.id
  description = "ID of the created IAM application"
}

output "application_name" {
  value       = scaleway_iam_application.cockpit_logs.name
  description = "Name of the created IAM application"
}

output "policy_id" {
  value       = scaleway_iam_policy.cockpit_logs_read.id
  description = "ID of the created IAM policy"
}

output "policy_name" {
  value       = scaleway_iam_policy.cockpit_logs_read.name
  description = "Name of the created IAM policy"
}

output "custom_policy_id" {
  value       = var.use_custom_policy ? scaleway_iam_policy.cockpit_logs_custom[0].id : null
  description = "ID of the custom IAM policy (if created)"
}

output "api_key_access_key" {
  value       = scaleway_iam_api_key.cockpit_logs.access_key
  description = "Access key (public part) of the API key"
  sensitive   = false
}

output "api_key_secret_key" {
  value       = scaleway_iam_api_key.cockpit_logs.secret_key
  description = "Secret key (private part) of the API key - store securely!"
  sensitive   = true
}

output "api_key_id" {
  value       = scaleway_iam_api_key.cockpit_logs.id
  description = "ID of the created API key"
}

output "api_key_created_at" {
  value       = scaleway_iam_api_key.cockpit_logs.created_at
  description = "Creation timestamp of the API key"
}

output "api_key_expires_at" {
  value       = scaleway_iam_api_key.cockpit_logs.expires_at
  description = "Expiration timestamp of the API key"
}

# ==============================================================================
# Connection Helper Outputs
# ==============================================================================

output "logs_endpoint_fr_par" {
  value       = "https://${var.default_project_id}.logs.cockpit.fr-par.scw.cloud"
  description = "Logs endpoint URL for France (Paris) region"
}

output "logs_endpoint_nl_ams" {
  value       = "https://${var.default_project_id}.logs.cockpit.nl-ams.scw.cloud"
  description = "Logs endpoint URL for Netherlands (Amsterdam) region"
}

output "logs_endpoint_pl_waw" {
  value       = "https://${var.default_project_id}.logs.cockpit.pl-waw.scw.cloud"
  description = "Logs endpoint URL for Poland (Warsaw) region"
}

# ==============================================================================
# Usage Instructions
# ==============================================================================

output "usage_instructions" {
  value = <<EOT
To use the API key for Cockpit logs access:

1. Set environment variables:
   export SCW_ACCESS_KEY="${scaleway_iam_api_key.cockpit_logs.access_key}"
   export SCW_SECRET_KEY="<secret_key_from_sensitive_output>"

2. Query logs using Scaleway CLI:
   scw cockpit data-source list project-id=${var.default_project_id}

3. Query logs using curl:
   curl -H "X-Scope-OrgID: ${var.default_project_id}" \\
        -H "Authorization: Bearer <token>" \\
        "https://${var.default_project_id}.logs.cockpit.fr-par.scw.cloud/loki/api/v1/query_range?query={app=\\"myapp\\"}"

4. Or use the test script:
   ./examples/s2s-vpn/basic/test-logs-connection.sh
EOT
  description = "Instructions for using the API key"
}