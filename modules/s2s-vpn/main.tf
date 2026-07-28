terraform {
  required_version = ">= 1.0.0"

  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = ">= 2.76.0"
    }
  }
}

# ==============================================================================
# VPC
# ==============================================================================
resource "scaleway_vpc" "main" {
  count      = var.vpc_id == null ? 1 : 0
  name       = "${var.name}-vpc"
  project_id = var.project_id
}

locals {
  vpc_id = var.vpc_id != null ? var.vpc_id : scaleway_vpc.main[0].id
}

# ==============================================================================
# Private Network
# ==============================================================================
resource "scaleway_vpc_private_network" "main" {
  count      = var.private_network_id == null ? 1 : 0
  name       = "${var.name}-pn"
  vpc_id     = local.vpc_id
  project_id = var.project_id

  ipv4_subnet {
    subnet = "10.0.1.0/24"
  }
}

locals {
  private_network_id = var.private_network_id != null ? var.private_network_id : scaleway_vpc_private_network.main[0].id
}

# ==============================================================================
# VPN Gateway
# ==============================================================================
resource "scaleway_s2s_vpn_gateway" "main" {
  count              = var.existing_gateway_id == null ? 1 : 0
  name               = "${var.name}-gateway"
  gateway_type       = var.gateway_type
  private_network_id = local.private_network_id
}

locals {
  vpn_gateway_id = var.existing_gateway_id != null ? var.existing_gateway_id : scaleway_s2s_vpn_gateway.main[0].id
}

# ==============================================================================
# Customer Gateway
# ==============================================================================
resource "scaleway_s2s_vpn_customer_gateway" "main" {
  name        = "${var.name}-customer-gw"
  ipv4_public = var.remote_peer_ip
  asn         = var.remote_asn
}

# ==============================================================================
# Routing Policy
# ==============================================================================
resource "scaleway_s2s_vpn_routing_policy" "main" {
  name              = "${var.name}-routing-policy"
  prefix_filter_in  = length(var.prefix_filter_in) > 0 ? var.prefix_filter_in : var.remote_subnets
  prefix_filter_out = length(var.prefix_filter_out) > 0 ? var.prefix_filter_out : var.local_subnets
}

# ==============================================================================
# VPN Connection
# ==============================================================================
resource "scaleway_s2s_vpn_connection" "main" {
  name                = "${var.name}-vpn-connection"
  vpn_gateway_id      = local.vpn_gateway_id
  customer_gateway_id = scaleway_s2s_vpn_customer_gateway.main.id
  initiation_policy   = var.initiation_policy
  enable_route_propagation = var.enable_route_propagation

  # BGP Configuration (if enabled)
  dynamic "bgp_config_ipv4" {
    for_each = var.enable_bgp ? [1] : []
    content {
      routing_policy_id = scaleway_s2s_vpn_routing_policy.main.id
      private_ip        = var.bgp_private_ip
      peer_private_ip   = var.bgp_peer_private_ip
    }
  }

  # IKEv2 Ciphers (Phase 1)
  ikev2_ciphers {
    encryption = var.ike_encryption
    integrity  = var.ike_integrity
    dh_group   = var.ike_dh_group
  }

  # ESP Ciphers (Phase 2) - PFS Configuration
  esp_ciphers {
    encryption = var.esp_encryption
    integrity  = var.esp_integrity
    dh_group   = var.esp_dh_group
  }

  # Tags must be a list of strings for Scaleway provider
  # Convert map to list of "key=value" strings
  tags = [for k, v in var.tags : "${k}=${v}"]
}
