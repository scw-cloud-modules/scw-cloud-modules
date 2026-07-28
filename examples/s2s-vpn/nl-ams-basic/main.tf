# Site-to-Site VPN Example - Netherlands (nl-ams) Region
# This example creates a VPN connection in the Netherlands region as an alternative to fr-par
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

# Provider configuration - Netherlands region
provider "scaleway" {
  project_id = var.scaleway_project_id
  zone       = var.scaleway_zone  # nl-ams-1 or nl-ams-2
}

# Create the VPN module
module "vpn" {
  source = "../../../modules/s2s-vpn"

  name           = "my-vpn-nl-ams"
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

# Outputs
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