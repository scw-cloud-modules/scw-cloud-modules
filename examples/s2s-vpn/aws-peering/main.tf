# AWS to Scaleway VPN Peering Example
# This example creates a VPN connection between Scaleway and AWS

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = ">= 2.76.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
    }
  }
}

# ==============================================================================
# Scaleway Configuration
# ==============================================================================

variable "scw_project_id" {
  type        = string
  description = "Scaleway project ID"
}

variable "scw_zone" {
  type        = string
  default     = "fr-par-1"
  description = "Scaleway zone"
}

variable "pre_shared_key" {
  type        = string
  description = "Pre-shared key for VPN authentication"
  sensitive   = true
}

# Scaleway VPN Module
module "scw_vpn" {
  source = "../../../modules/s2s-vpn"

  name           = "aws-peering"
  project_id     = var.scw_project_id
  zone           = var.scw_zone
  remote_peer_ip = aws_vpn_connection.main.tunnel1_ip_address
  pre_shared_key = var.pre_shared_key

  local_subnets  = ["10.0.0.0/16"]
  remote_subnets = ["172.16.0.0/16"]

  # BGP Configuration for dynamic routing
  enable_bgp = true
  remote_asn = 64512 # AWS default ASN

  tags = {
    Environment = "production"
    Peer        = "aws"
  }
}

# ==============================================================================
# AWS Configuration
# ==============================================================================

provider "aws" {
  region = "eu-west-1"
}

# AWS VPC
resource "aws_vpc" "main" {
  cidr_block = "172.16.0.0/16"
  tags = {
    Name = "aws-vpc"
  }
}

# Customer Gateway (Scaleway side)
resource "aws_customer_gateway" "scw" {
  bgp_asn   = 65000
  ip_address = module.scw_vpn.gateway_public_ip
  type      = "ipsec.1"
  tags = {
    Name = "scaleway-cgw"
  }
}

# VPN Gateway
resource "aws_vpn_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "aws-vgw"
  }
}

# VPN Connection
resource "aws_vpn_connection" "main" {
  vpn_gateway_id      = aws_vpn_gateway.main.id
  customer_gateway_id = aws_customer_gateway.scw.id
  type                = "ipsec.1"
  static_routes_only  = !var.enable_bgp

  tags = {
    Name = "scw-aws-vpn"
  }
}

# VPN Gateway Route Propagation
resource "aws_vpn_gateway_route_propagation" "main" {
  vpn_gateway_id = aws_vpn_gateway.main.id
  route_table_id = aws_vpc.main.main_route_table_id
}

# Outputs
output "scw_vpn_gateway_id" {
  value       = module.scw_vpn.gateway_id
  description = "Scaleway VPN gateway ID"
}

output "scw_gateway_public_ip" {
  value       = module.scw_vpn.gateway_public_ip
  description = "Scaleway VPN gateway public IP"
}

output "aws_vpn_connection_id" {
  value       = aws_vpn_connection.main.id
  description = "AWS VPN connection ID"
}

output "aws_tunnel1_ip" {
  value       = aws_vpn_connection.main.tunnel1_ip_address
  description = "AWS tunnel 1 IP address"
}