# ==============================================================================
# VPC Outputs
# ==============================================================================
output "vpc_id" {
  description = "ID of the VPC"
  value       = scaleway_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = var.vpc_cidr
}

# ==============================================================================
# Private Network Outputs
# ==============================================================================
output "private_network_ids" {
  description = "Map of private network IDs"
  value = {
    for key, pn in scaleway_vpc_private_network.main : key => pn.id
  }
}

output "private_network_subnets" {
  description = "Map of private network IPv4 subnets"
  value = {
    for key, pn in scaleway_vpc_private_network.main : key => pn.ipv4_subnet[0].subnet
  }
}

output "private_network_names" {
  description = "Map of private network names"
  value = {
    for key, pn in scaleway_vpc_private_network.main : key => pn.name
  }
}

# ==============================================================================
# Public Gateway Outputs
# ==============================================================================
output "public_gateway_id" {
  description = "ID of the public gateway (if enabled)"
  value       = var.enable_public_gateway ? scaleway_vpc_public_gateway.main[0].id : null
}

output "public_gateway_ip" {
  description = "Public IP of the gateway (if enabled)"
  value       = var.enable_public_gateway ? scaleway_vpc_public_gateway.main[0].ip_address : null
}

output "public_gateway_mac" {
  description = "MAC address of the public gateway (if enabled)"
  value       = var.enable_public_gateway ? scaleway_vpc_public_gateway.main[0].mac_address : null
}

# ==============================================================================
# Security Group Outputs
# ==============================================================================
output "security_group_ids" {
  description = "Map of security group IDs"
  value = {
    for key, sg in scaleway_instance_security_group.main : key => sg.id
  }
}

output "default_security_group_id" {
  description = "ID of the default security group"
  value       = scaleway_instance_security_group.default.id
}

# ==============================================================================
# Network Summary
# ==============================================================================
output "network_summary" {
  description = "Summary of the VPC network configuration"
  value = {
    vpc_id              = scaleway_vpc.main.id
    vpc_cidr            = var.vpc_cidr
    private_networks    = length(scaleway_vpc_private_network.main)
    public_gateway      = var.enable_public_gateway
    security_groups     = length(scaleway_instance_security_group.main)
    ipv6_enabled        = var.enable_ipv6
  }
}