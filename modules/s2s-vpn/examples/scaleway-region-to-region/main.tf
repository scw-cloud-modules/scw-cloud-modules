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
# Provider for France (fr-par-1)
# ==============================================================================
provider "scaleway" {
  alias      = "france"
  zone       = "fr-par-1"
  project_id = var.project_id_fr
}

# ==============================================================================
# Provider for Netherlands (nl-ams-1)
# ==============================================================================
provider "scaleway" {
  alias      = "netherlands"
  zone       = "nl-ams-1"
  project_id = var.project_id_nl
}

# ==============================================================================
# FRANCE SIDE (fr-par-1)
# ==============================================================================

# VPC France
resource "scaleway_vpc" "france" {
  provider   = scaleway.france
  name       = "france-vpc"
  project_id = var.project_id_fr
}

# Private Network France
resource "scaleway_vpc_private_network" "france" {
  provider   = scaleway.france
  name       = "france-pn"
  vpc_id     = scaleway_vpc.france.id
  project_id = var.project_id_fr

  ipv4_subnet {
    subnet = "10.0.1.0/24"
  }
}

# VPN Gateway France
resource "scaleway_s2s_vpn_gateway" "france" {
  provider           = scaleway.france
  name               = "france-vpn-gateway"
  gateway_type       = "VGW-S"
  private_network_id = scaleway_vpc_private_network.france.id
}

# Customer Gateway France (points to Netherlands VPN Gateway)
resource "scaleway_s2s_vpn_customer_gateway" "france" {
  provider    = scaleway.france
  name        = "france-customer-gw-nl"
  ipv4_public = scaleway_s2s_vpn_gateway.netherlands.ip_address
  asn         = var.asn_france
}

# Routing Policy France
resource "scaleway_s2s_vpn_routing_policy" "france" {
  provider          = scaleway.france
  name              = "france-routing-policy"
  prefix_filter_in  = ["10.1.0.0/16"]  # Netherlands networks
  prefix_filter_out = ["10.0.0.0/16"]  # France networks
}

# VPN Connection France
resource "scaleway_s2s_vpn_connection" "france" {
  provider               = scaleway.france
  name                   = "france-to-netherlands-vpn"
  vpn_gateway_id         = scaleway_s2s_vpn_gateway.france.id
  customer_gateway_id    = scaleway_s2s_vpn_customer_gateway.france.id
  initiation_policy      = "customer_gateway"
  enable_route_propagation = true

  bgp_config_ipv4 {
    routing_policy_id = scaleway_s2s_vpn_routing_policy.france.id
    private_ip        = "169.254.10.1/30"
    peer_private_ip   = "169.254.10.2/30"
  }

  # IKEv2 Ciphers (Phase 1) - PFS Configuration
  ikev2_ciphers {
    encryption = "aes256"
    integrity  = "sha256"
    dh_group   = var.ike_dh_group
  }

  # ESP Ciphers (Phase 2) - PFS Configuration
  esp_ciphers {
    encryption = "aes256"
    integrity  = "sha256"
    dh_group   = var.esp_dh_group
  }

  depends_on = [scaleway_s2s_vpn_gateway.netherlands]
}

# ==============================================================================
# NETHERLANDS SIDE (nl-ams-1)
# ==============================================================================

# VPC Netherlands
resource "scaleway_vpc" "netherlands" {
  provider   = scaleway.netherlands
  name       = "netherlands-vpc"
  project_id = var.project_id_nl
}

# Private Network Netherlands
resource "scaleway_vpc_private_network" "netherlands" {
  provider   = scaleway.netherlands
  name       = "netherlands-pn"
  vpc_id     = scaleway_vpc.netherlands.id
  project_id = var.project_id_nl

  ipv4_subnet {
    subnet = "10.1.1.0/24"
  }
}

# VPN Gateway Netherlands
resource "scaleway_s2s_vpn_gateway" "netherlands" {
  provider           = scaleway.netherlands
  name               = "netherlands-vpn-gateway"
  gateway_type       = "VGW-S"
  private_network_id = scaleway_vpc_private_network.netherlands.id
}

# Customer Gateway Netherlands (points to France VPN Gateway)
resource "scaleway_s2s_vpn_customer_gateway" "netherlands" {
  provider    = scaleway.netherlands
  name        = "netherlands-customer-gw-fr"
  ipv4_public = scaleway_s2s_vpn_gateway.france.ip_address
  asn         = var.asn_netherlands
}

# Routing Policy Netherlands
resource "scaleway_s2s_vpn_routing_policy" "netherlands" {
  provider          = scaleway.netherlands
  name              = "netherlands-routing-policy"
  prefix_filter_in  = ["10.0.0.0/16"]  # France networks
  prefix_filter_out = ["10.1.0.0/16"]  # Netherlands networks
}

# VPN Connection Netherlands
resource "scaleway_s2s_vpn_connection" "netherlands" {
  provider               = scaleway.netherlands
  name                   = "netherlands-to-france-vpn"
  vpn_gateway_id         = scaleway_s2s_vpn_gateway.netherlands.id
  customer_gateway_id    = scaleway_s2s_vpn_customer_gateway.netherlands.id
  initiation_policy      = "customer_gateway"
  enable_route_propagation = true

  bgp_config_ipv4 {
    routing_policy_id = scaleway_s2s_vpn_routing_policy.netherlands.id
    private_ip        = "169.254.10.2/30"
    peer_private_ip   = "169.254.10.1/30"
  }

  # IKEv2 Ciphers (Phase 1) - PFS Configuration
  ikev2_ciphers {
    encryption = "aes256"
    integrity  = "sha256"
    dh_group   = var.ike_dh_group
  }

  # ESP Ciphers (Phase 2) - PFS Configuration
  esp_ciphers {
    encryption = "aes256"
    integrity  = "sha256"
    dh_group   = var.esp_dh_group
  }

  depends_on = [scaleway_s2s_vpn_gateway.france]
}