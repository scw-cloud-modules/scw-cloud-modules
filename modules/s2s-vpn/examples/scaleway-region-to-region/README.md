# Scaleway Region-to-Region Site-to-Site VPN

This example demonstrates how to create a Site-to-Site VPN connection between two Scaleway regions (e.g., France (fr-par-1) and Netherlands (nl-ams-1)) using the Scaleway S2S VPN service on both sides.

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    Scaleway France (fr-par-1)                           │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐             │
│  │  VPC        │──│  Private    │──│  S2S VPN Gateway    │             │
│  │  10.0.0.0/16│  │  Network    │  │  (VGW-S)            │             │
│  │             │  │  10.0.1.0/24│  │  IP: 51.15.X.X      │             │
│  └─────────────┘  └─────────────┘  └──────────┬──────────┘             │
│                                               │                        │
│                                               │ IPSec Tunnel with PFS   │
│                                               │ over Internet           │
│                                               │                        │
└───────────────────────────────────────────────┼────────────────────────┘
                                                │
                                                │
┌───────────────────────────────────────────────┼────────────────────────┐
│                                               │                        │
│  ┌────────────────────────────────────────────┼────────────────────┐   │
│  │  S2S VPN Gateway                          │    Private         │   │
│  │  (VGW-S)                                  │    Network         │   │
│  │  IP: 51.144.X.X                           │    10.1.1.0/24     │   │
│  └──────────┬────────────────────────────────┼───┬─────────────┐   │
│             │                                │   │  VPC        │   │
│             │                          Customer  │  10.1.0.0/16│   │
│             │                          Gateway  │             │   │
│             │                                │   │             │   │
│             └────────────────────────────────┴───┘             │   │
│                                                                │   │
│                    Scaleway Netherlands (nl-ams-1)             │   │
└────────────────────────────────────────────────────────────────┘   │
```

## Prerequisites

- Scaleway account with access to multiple regions
- Two project IDs (one for each region) or single project with multi-region access
- Terraform >= 1.0.0
- Scaleway Provider >= 2.76.0

## Usage

### Option 1: Single Configuration (Both Regions in One Apply)

```bash
cd terraform-modules/site-to-site-vpn/examples/scaleway-region-to-region

# Initialize Terraform
terraform init

# Review the plan
terraform plan -var="project_id_fr=YOUR_FR_PROJECT_ID" \
               -var="project_id_nl=YOUR_NL_PROJECT_ID" \
               -var="psk=YOUR_SECURE_PSK"

# Apply the configuration
terraform apply -var="project_id_fr=YOUR_FR_PROJECT_ID" \
                -var="project_id_nl=YOUR_NL_PROJECT_ID" \
                -var="psk=YOUR_SECURE_PSK"
```

### Option 2: Deploy Regions Separately

Deploy France side first, then Netherlands side using the France gateway IP.

## Configuration Files

### main.tf

```hcl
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
  provider              = scaleway.france
  name                  = "france-to-netherlands-vpn"
  vpn_gateway_id        = scaleway_s2s_vpn_gateway.france.id
  customer_gateway_id   = scaleway_s2s_vpn_customer_gateway.france.id
  initiation_policy     = "customer_gateway"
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
    dh_group   = "modp2048"  # PFS enabled
  }

  # ESP Ciphers (Phase 2) - PFS Configuration
  esp_ciphers {
    encryption = "aes256"
    integrity  = "sha256"
    dh_group   = "modp2048"  # PFS enabled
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
  provider              = scaleway.netherlands
  name                  = "netherlands-to-france-vpn"
  vpn_gateway_id        = scaleway_s2s_vpn_gateway.netherlands.id
  customer_gateway_id   = scaleway_s2s_vpn_customer_gateway.netherlands.id
  initiation_policy     = "customer_gateway"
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
    dh_group   = "modp2048"  # PFS enabled
  }

  # ESP Ciphers (Phase 2) - PFS Configuration
  esp_ciphers {
    encryption = "aes256"
    integrity  = "sha256"
    dh_group   = "modp2048"  # PFS enabled
  }

  depends_on = [scaleway_s2s_vpn_gateway.france]
}
```

### variables.tf

```hcl
variable "project_id_fr" {
  description = "Scaleway project ID for France region (fr-par-1)"
  type        = string
}

variable "project_id_nl" {
  description = "Scaleway project ID for Netherlands region (nl-ams-1)"
  type        = string
}

variable "psk" {
  description = "Pre-shared key for IKE authentication"
  type        = string
  sensitive   = true
}

variable "asn_france" {
  description = "BGP ASN for France side"
  type        = number
  default     = 65001
}

variable "asn_netherlands" {
  description = "BGP ASN for Netherlands side"
  type        = number
  default     = 65002
}

variable "ike_dh_group" {
  description = "IKE DH group for PFS"
  type        = string
  default     = "modp2048"
}

variable "esp_dh_group" {
  description = "ESP DH group for PFS"
  type        = string
  default     = "modp2048"
}
```

### outputs.tf

```hcl
# France Outputs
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

# Netherlands Outputs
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

# Connection Info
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
```

### terraform.tfvars.example

```hcl
# Copy this file to terraform.tfvars and fill in your values

project_id_fr = "11111111-1111-1111-1111-111111111111"  # France project ID
project_id_nl = "22222222-2222-2222-2222-222222222222"  # Netherlands project ID
psk           = "change-this-to-a-secure-random-string"  # Pre-shared key
asn_france    = 65001
asn_netherlands = 65002
```

## PFS Configuration

Both sides are configured with Perfect Forward Secrecy:

| Parameter | Value | Description |
|-----------|-------|-------------|
| `ike_dh_group` | `modp2048` | DH Group 14 for IKE Phase 1 |
| `esp_dh_group` | `modp2048` | DH Group 14 for ESP Phase 2 (PFS) |
| `encryption` | `aes256` | AES-256 encryption |
| `integrity` | `sha256` | SHA-256 integrity |

## BGP Configuration

| Side | Local IP | Peer IP | ASN |
|------|----------|---------|-----|
| France | 169.254.10.1/30 | 169.254.10.2/30 | 65001 |
| Netherlands | 169.254.10.2/30 | 169.254.10.1/30 | 65002 |

## Verification

After deployment, verify the VPN connection:

```bash
# Check VPN connection status
terraform output france_vpn_connection_status
terraform output netherlands_vpn_connection_status

# Get gateway IPs
terraform output france_vpn_gateway_ip
terraform output netherlands_vpn_gateway_ip

# Full tunnel info
terraform output tunnel_info
```

## Testing Connectivity

```bash
# From a VM in France (10.0.1.x), ping a VM in Netherlands (10.1.1.x)
ping 10.1.1.10

# Test with traceroute
traceroute 10.1.1.10

# Check BGP sessions (from VM with BGP client)
show ip bgp summary
```

## Cleanup

```bash
terraform destroy -var="project_id_fr=YOUR_FR_PROJECT_ID" \
                  -var="project_id_nl=YOUR_NL_PROJECT_ID" \
                  -var="psk=YOUR_SECURE_PSK"
```

## Troubleshooting

### VPN Connection Not Establishing

1. Verify both gateways have public IPs
2. Check that security groups allow UDP 500 and 4500
3. Verify PSK matches on both sides
4. Check DH groups match on both sides

### BGP Not Working

1. Verify BGP IPs are correct (should be /30 subnet)
2. Check ASNs are different
3. Verify routing policies allow the correct prefixes

### PFS Not Enabled

Check the ESP configuration includes `dh_group`:
```hcl
esp_ciphers {
  encryption = "aes256"
  integrity  = "sha256"
  dh_group   = "modp2048"  # This enables PFS
}