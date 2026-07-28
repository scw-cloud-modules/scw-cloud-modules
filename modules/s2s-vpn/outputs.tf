# ==============================================================================
# VPC Outputs
# ==============================================================================
output "vpc_id" {
  description = "ID of the VPC"
  value       = local.vpc_id
}

# ==============================================================================
# Private Network Outputs
# ==============================================================================
output "private_network_id" {
  description = "ID of the Private Network"
  value       = local.private_network_id
}

# ==============================================================================
# VPN Gateway Outputs
# ==============================================================================
output "vpn_gateway_id" {
  description = "ID of the VPN Gateway"
  value       = local.vpn_gateway_id
}

# Note: The S2S VPN Gateway doesn't expose a direct public_ip attribute.
# The gateway IP is typically the endpoint IP from the connection details.
# For now, we output the gateway ID which can be used to look up the IP via CLI/API.
output "gateway_id" {
  description = "ID of the VPN Gateway (use this to lookup endpoint IP via Scaleway CLI/API)"
  value       = local.vpn_gateway_id
}

# ==============================================================================
# Customer Gateway Outputs
# ==============================================================================
output "customer_gateway_id" {
  description = "ID of the Customer Gateway"
  value       = scaleway_s2s_vpn_customer_gateway.main.id
}

output "customer_gateway_public_ip" {
  description = "Public IP of the remote peer (Customer Gateway)"
  value       = var.remote_peer_ip
}

# ==============================================================================
# VPN Connection Outputs
# ==============================================================================
output "vpn_connection_id" {
  description = "ID of the VPN Connection"
  value       = scaleway_s2s_vpn_connection.main.id
}

output "vpn_connection_status" {
  description = "Status of the VPN connection"
  value       = scaleway_s2s_vpn_connection.main.status
}

# ==============================================================================
# Routing Policy Outputs
# ==============================================================================
output "routing_policy_id" {
  description = "ID of the Routing Policy"
  value       = scaleway_s2s_vpn_routing_policy.main.id
}

output "prefix_filter_in" {
  description = "Routes accepted from remote peer"
  value       = scaleway_s2s_vpn_routing_policy.main.prefix_filter_in
}

output "prefix_filter_out" {
  description = "Routes advertised to remote peer"
  value       = scaleway_s2s_vpn_routing_policy.main.prefix_filter_out
}

# ==============================================================================
# BGP Configuration Outputs
# ==============================================================================
output "bgp_local_ip" {
  description = "BGP local IP address"
  value       = var.enable_bgp ? var.bgp_private_ip : null
}

output "bgp_peer_ip" {
  description = "BGP peer IP address"
  value       = var.enable_bgp ? var.bgp_peer_private_ip : null
}

output "remote_asn" {
  description = "Remote peer BGP ASN"
  value       = var.remote_asn
}

# ==============================================================================
# PFS Configuration Outputs
# ==============================================================================
output "ike_dh_group" {
  description = "IKE DH group configured"
  value       = var.ike_dh_group
}

output "esp_dh_group" {
  description = "ESP DH group configured (PFS)"
  value       = var.esp_dh_group
}

output "pfs_enabled" {
  description = "Whether Perfect Forward Secrecy is enabled"
  value       = var.esp_dh_group != null && var.esp_dh_group != ""
}