# Basic Site-to-Site VPN Example
# This example creates a simple VPN connection between Scaleway and an on-premises network
#
# Usage:
#   1. Copy terraform.tfvars.example to terraform.tfvars and fill in your values
#   2. Run: terraform init
#   3. Run: terraform plan
#   4. Run: terraform apply
#
# Log Levels: TRACE > DEBUG > INFO > WARN > ERROR
# Set TF_LOG environment variable to control Terraform log level
# Example: export TF_LOG=DEBUG (Linux/Mac) or $env:TF_LOG="DEBUG" (PowerShell)

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = ">= 2.76.0"
    }
  }
}

# Provider configuration
provider "scaleway" {
  project_id = var.scaleway_project_id
  zone       = var.scaleway_zone
}

# Create the VPN module
module "vpn" {
  source = "../../../modules/s2s-vpn"

  name           = "my-vpn"
  project_id     = var.scaleway_project_id
  zone           = var.scaleway_zone
  remote_peer_ip = var.remote_peer_ip
  pre_shared_key = var.pre_shared_key

  # Local and remote subnets
  local_subnets  = var.local_subnets
  remote_subnets = var.remote_subnets

  # Gateway configuration
  gateway_type = var.gateway_type

  # VPN connection settings
  initiation_policy        = var.initiation_policy
  enable_route_propagation = var.enable_route_propagation
  enable_bgp               = var.enable_bgp

  # BGP configuration (if enabled)
  bgp_private_ip        = var.bgp_private_ip
  bgp_peer_private_ip   = var.bgp_peer_private_ip

  # IKE/IPsec configuration
  ike_encryption  = var.ike_encryption
  ike_integrity   = var.ike_integrity
  ike_dh_group    = var.ike_dh_group
  esp_encryption  = var.esp_encryption
  esp_integrity   = var.esp_integrity
  esp_dh_group    = var.esp_dh_group

  tags = var.tags
}

# ==============================================================================
# IAM Cockpit Logs Module - For accessing logs without VPN
# ==============================================================================

module "cockpit_logs_iam" {
  source = "../../../modules/iam-cockpit-logs"

  # Use the same project ID as the VPN
  default_project_id = var.scaleway_project_id
  project_ids        = [var.scaleway_project_id]

  # Application naming
  application_name        = "vpn-logs-access"
  application_description = "API key for accessing Cockpit logs for VPN monitoring"

  # Use custom policy for explicit permissions
  use_custom_policy = true

  # API key expiration (1 year)
  api_key_expires_at = timeadd(timestamp(), "8760h")

  # Tags
  tags = merge(var.tags, {
    Purpose = "logs-access"
  })
}

# ==============================================================================
# Outputs
# ==============================================================================

output "vpn_gateway_id" {
  value       = module.vpn.gateway_id
  description = "ID of the created VPN gateway (use this to lookup endpoint IP via Scaleway CLI/API)"
}

output "private_network_id" {
  value       = module.vpn.private_network_id
  description = "ID of the private network"
}

output "vpc_id" {
  value       = module.vpn.vpc_id
  description = "ID of the VPC"
}

output "customer_gateway_id" {
  value       = module.vpn.customer_gateway_id
  description = "ID of the customer gateway"
}

output "customer_gateway_public_ip" {
  value       = module.vpn.customer_gateway_public_ip
  description = "Public IP of the customer gateway (remote peer)"
}

output "vpn_connection_id" {
  value       = module.vpn.vpn_connection_id
  description = "ID of the VPN connection"
}

output "vpn_connection_status" {
  value       = module.vpn.vpn_connection_status
  description = "Status of the VPN connection"
}

output "routing_policy_id" {
  value       = module.vpn.routing_policy_id
  description = "ID of the routing policy"
}

output "bgp_local_ip" {
  value       = module.vpn.bgp_local_ip
  description = "BGP local IP address (if BGP is enabled)"
}

output "bgp_peer_ip" {
  value       = module.vpn.bgp_peer_ip
  description = "BGP peer IP address (if BGP is enabled)"
}

output "remote_asn" {
  value       = module.vpn.remote_asn
  description = "Remote peer BGP ASN"
}

output "pfs_enabled" {
  value       = module.vpn.pfs_enabled
  description = "Whether Perfect Forward Secrecy is enabled"
}

# ==============================================================================
# IAM Cockpit Logs Outputs
# ==============================================================================

output "logs_api_key_access_key" {
  value       = module.cockpit_logs_iam.api_key_access_key
  description = "Access key for Cockpit logs API"
  sensitive   = false
}

output "logs_api_key_secret_key" {
  value       = module.cockpit_logs_iam.api_key_secret_key
  description = "Secret key for Cockpit logs API - STORE SECURELY!"
  sensitive   = true
}

output "logs_application_id" {
  value       = module.cockpit_logs_iam.application_id
  description = "ID of the IAM application for logs access"
}

output "logs_policy_id" {
  value       = module.cockpit_logs_iam.policy_id
  description = "ID of the IAM policy for logs access"
}

output "logs_endpoint" {
  value       = module.cockpit_logs_iam.logs_endpoint_fr_par
  description = "Logs endpoint URL for France (Paris) region"
}

output "logs_endpoint_nl_ams" {
  value       = module.cockpit_logs_iam.logs_endpoint_nl_ams
  description = "Logs endpoint URL for Netherlands (Amsterdam) region - alternative region"
}

output "logs_endpoint_pl_waw" {
  value       = module.cockpit_logs_iam.logs_endpoint_pl_waw
  description = "Logs endpoint URL for Poland (Warsaw) region - alternative region"
}

# ==============================================================================
# Connection Test Instructions
# ==============================================================================

output "connection_test_instructions" {
  value = <<EOT
CONNECTION TEST INSTRUCTIONS

1. TEST LOGS ENDPOINT CONNECTIVITY (No VPN required - public API):

   The logs endpoint is accessible via public internet with proper authentication.
   
   Set environment variables:
   export SCW_ACCESS_KEY="${module.cockpit_logs_iam.api_key_access_key}"
   export SCW_SECRET_KEY="<get_from_sensitive_output>"
   export SCW_DEFAULT_PROJECT_ID="${var.scaleway_project_id}"

   Test with Scaleway CLI:
   scw cockpit data-source list project-id=${var.scaleway_project_id}

   Test with curl:
   curl -H "X-Scope-OrgID: ${var.scaleway_project_id}" \
        -H "Authorization: Bearer <token>" \
        "${module.cockpit_logs_iam.logs_endpoint_fr_par}/loki/api/v1/labels"

2. TEST VPN CONNECTION STATUS:

   Check VPN status:
   terraform output vpn_connection_status

   If status is "down", verify:
   - Remote peer IP is correct (not a test IP like 203.0.113.1)
   - Pre-shared key matches on both ends
   - Firewall allows UDP 500 and 4500
   - Initiation policy matches your setup

3. ALTERNATIVE REGIONS:

   If fr-par region has issues, try:
   - nl-ams: ${module.cockpit_logs_iam.logs_endpoint_nl_ams}
   - pl-waw: ${module.cockpit_logs_iam.logs_endpoint_pl_waw}

   See examples/s2s-vpn/nl-ams-basic/ for Netherlands region example.

4. QUICK TEST SCRIPT:

   Run the test script:
   ./test-logs-connection.sh

   Or PowerShell:
   .\test-logs-connection.ps1

EOT
  description = "Instructions for testing connections"
  sensitive   = true
}
