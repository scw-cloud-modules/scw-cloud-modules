# ==============================================================================
# France Outputs
# ==============================================================================

output "france_vpc_id" {
  description = "VPC ID in France"
  value       = scaleway_vpc.france.id
}

output "france_private_network_id" {
  description = "Private Network ID in France"
  value       = scaleway_vpc_private_network.france.id
}

output "france_vpn_gateway_id" {
  description = "VPN Gateway ID in France"
  value       = scaleway_s2s_vpn_gateway.france.id
}

output "france_vpn_gateway_ip" {
  description = "VPN Gateway Public IP in France"
  value       = scaleway_s2s_vpn_gateway.france.ip_address
}

output "france_vpn_connection_id" {
  description = "VPN Connection ID in France"
  value       = scaleway_s2s_vpn_connection.france.id
}

output "france_vpn_connection_status" {
  description = "VPN Connection Status in France"
  value       = scaleway_s2s_vpn_connection.france.status
}

# ==============================================================================
# Netherlands Outputs
# ==============================================================================

output "netherlands_vpc_id" {
  description = "VPC ID in Netherlands"
  value       = scaleway_vpc.netherlands.id
}

output "netherlands_private_network_id" {
  description = "Private Network ID in Netherlands"
  value       = scaleway_vpc_private_network.netherlands.id
}

output "netherlands_vpn_gateway_id" {
  description = "VPN Gateway ID in Netherlands"
  value       = scaleway_s2s_vpn_gateway.netherlands.id
}

output "netherlands_vpn_gateway_ip" {
  description = "VPN Gateway Public IP in Netherlands"
  value       = scaleway_s2s_vpn_gateway.netherlands.ip_address
}

output "netherlands_vpn_connection_id" {
  description = "VPN Connection ID in Netherlands"
  value       = scaleway_s2s_vpn_connection.netherlands.id
}

output "netherlands_vpn_connection_status" {
  description = "VPN Connection Status in Netherlands"
  value       = scaleway_s2s_vpn_connection.netherlands.status
}

# ==============================================================================
# Connection Info
# ==============================================================================

output "tunnel_info" {
  description = "VPN Tunnel connection information"
  value = {
    france_gateway_ip      = scaleway_s2s_vpn_gateway.france.ip_address
    netherlands_gateway_ip = scaleway_s2s_vpn_gateway.netherlands.ip_address
    bgp_local_ip_fr        = "169.254.10.1/30"
    bgp_peer_ip_fr         = "169.254.10.2/30"
    bgp_local_ip_nl        = "169.254.10.2/30"
    bgp_peer_ip_nl         = "169.254.10.1/30"
    pfs_enabled            = true
    ike_dh_group           = var.ike_dh_group
    esp_dh_group           = var.esp_dh_group
  }
}

output "pfs_configuration" {
  description = "PFS configuration details"
  value = {
    ike_dh_group = var.ike_dh_group
    esp_dh_group = var.esp_dh_group
    pfs_enabled  = var.esp_dh_group != null && var.esp_dh_group != ""
  }
}