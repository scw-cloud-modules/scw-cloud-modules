# Site-to-Site VPN Terraform Module

This Terraform module creates a complete Site-to-Site VPN infrastructure on Scaleway with Perfect Forward Secrecy (PFS) enabled.

## Features

- Creates VPC and Private Network
- Provisions S2S VPN Gateway
- Configures Customer Gateway for remote peer
- Sets up VPN Connection with PFS enabled
- Configures BGP routing (optional)
- Supports dual tunnel for high availability
- Compatible with AWS, Azure, and other IPsec peers

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Remote Site                             │
│                     (AWS/Azure/etc.)                        │
│                     ┌─────────────┐                         │
│                     │ Customer    │                         │
│                     │ Gateway     │                         │
│                     └──────┬──────┘                         │
│                            │                                │
│                            │ IPSec Tunnel with PFS          │
│                            │                                │
└────────────────────────────┼────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│                     Scaleway Side                           │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │  VPC        │──│  Private    │──│  S2S VPN Gateway    │  │
│  │             │  │  Network    │  │  (VGW-S/M/L)        │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## Usage

### Basic Example

```hcl
module "site_to_site_vpn" {
  source = "github.com/your-org/terraform-modules//site-to-site-vpn"

  # General
  name       = "my-vpn"
  project_id = "11111111-1111-1111-1111-111111111111"
  zone       = "fr-par-1"

  # Remote peer configuration
  remote_peer_ip = "203.0.113.1"
  remote_asn     = 65000
  pre_shared_key = "your-secure-pre-shared-key"

  # Network configuration
  local_subnets  = ["10.0.1.0/24"]
  remote_subnets = ["10.0.0.0/16"]

  # PFS Configuration
  ike_dh_group   = "modp2048"
  esp_dh_group   = "modp2048"
  ike_encryption = "aes256"
  ike_integrity  = "sha256"
  esp_encryption = "aes256"
  esp_integrity  = "sha256"
}
```

### AWS Site-to-Site VPN Example

```hcl
module "aws_vpn" {
  source = "github.com/your-org/terraform-modules//site-to-site-vpn"

  name       = "aws-vpn"
  project_id = var.project_id
  zone       = "fr-par-1"

  # AWS VPN Tunnel 1
  remote_peer_ip = "3.248.0.1"  # AWS VPN endpoint IP
  remote_asn     = 64512        # AWS ASN
  pre_shared_key = var.aws_psk_tunnel1

  local_subnets  = ["10.0.1.0/24"]
  remote_subnets = ["10.0.0.0/16"]

  # PFS with modp2048 (matches AWS group14)
  ike_dh_group   = "modp2048"
  esp_dh_group   = "modp2048"
}
```

### Dual Tunnel for High Availability

```hcl
# Tunnel 1 (Primary)
module "vpn_tunnel1" {
  source = "github.com/your-org/terraform-modules//site-to-site-vpn"

  name              = "vpn-tunnel1"
  project_id        = var.project_id
  zone              = "fr-par-1"
  
  remote_peer_ip    = "3.248.0.1"
  remote_asn        = 64512
  pre_shared_key    = var.psk_tunnel1
  
  local_subnets     = ["10.0.1.0/24"]
  remote_subnets    = ["10.0.0.0/16"]
  
  # Shared gateway
  existing_gateway_id = scaleway_s2s_vpn_gateway.main.id
  
  ike_dh_group = "modp2048"
  esp_dh_group = "modp2048"
}

# Tunnel 2 (Backup)
module "vpn_tunnel2" {
  source = "github.com/your-org/terraform-modules//site-to-site-vpn"

  name              = "vpn-tunnel2"
  project_id        = var.project_id
  zone              = "fr-par-1"
  
  remote_peer_ip    = "3.248.0.2"
  remote_asn        = 64512
  pre_shared_key    = var.psk_tunnel2
  
  local_subnets     = ["10.0.1.0/24"]
  remote_subnets    = ["10.0.0.0/16"]
  
  # Shared gateway
  existing_gateway_id = scaleway_s2s_vpn_gateway.main.id
  
  ike_dh_group = "modp2048"
  esp_dh_group = "modp2048"
}
```

## Module Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `name` | Name prefix for all resources | `string` | n/a | yes |
| `project_id` | Scaleway project ID | `string` | n/a | yes |
| `zone` | Scaleway zone | `string` | `"fr-par-1"` | no |
| `remote_peer_ip` | Public IP of the remote VPN gateway | `string` | n/a | yes |
| `remote_asn` | BGP ASN of the remote peer | `number` | `65000` | no |
| `pre_shared_key` | Pre-shared key for IKE authentication | `string` | n/a | yes |
| `local_subnets` | Local subnets to advertise | `list(string)` | n/a | yes |
| `remote_subnets` | Remote subnets to accept | `list(string)` | n/a | yes |
| `vpc_id` | Existing VPC ID to attach to | `string` | `null` | no |
| `private_network_id` | Existing Private Network ID | `string` | `null` | no |
| `existing_gateway_id` | Existing VPN Gateway ID (for dual tunnel) | `string` | `null` | no |
| `gateway_type` | VPN Gateway type | `string` | `"VGW-S"` | no |
| `ike_dh_group` | IKE DH group for PFS | `string` | `"modp2048"` | no |
| `esp_dh_group` | ESP DH group for PFS | `string` | `"modp2048"` | no |
| `ike_encryption` | IKE encryption algorithm | `string` | `"aes256"` | no |
| `ike_integrity` | IKE integrity algorithm | `string` | `"sha256"` | no |
| `esp_encryption` | ESP encryption algorithm | `string` | `"aes256"` | no |
| `esp_integrity` | ESP integrity algorithm | `string` | `"sha256"` | no |
| `enable_bgp` | Enable BGP routing | `bool` | `true` | no |
| `bgp_private_ip` | BGP private IP for local side | `string` | `"169.254.0.1/30"` | no |
| `bgp_peer_private_ip` | BGP private IP for remote peer | `string` | `"169.254.0.2/30"` | no |
| `initiation_policy` | Who initiates the VPN connection | `string` | `"customer_gateway"` | no |
| `enable_route_propagation` | Enable automatic route propagation | `bool` | `true` | no |
| `prefix_filter_in` | Routes accepted from remote | `list(string)` | `[]` | no |
| `prefix_filter_out` | Routes advertised to remote | `list(string)` | `[]` | no |
| `tags` | Tags for all resources | `map(string)` | `{}` | no |

## Module Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the created VPC |
| `private_network_id` | ID of the created Private Network |
| `vpn_gateway_id` | ID of the created VPN Gateway |
| `customer_gateway_id` | ID of the created Customer Gateway |
| `vpn_connection_id` | ID of the created VPN Connection |
| `routing_policy_id` | ID of the created Routing Policy |
| `gateway_public_ip` | Public IP of the VPN Gateway |

## DH Group Options

| DH Group | Type | Bits | Security Level |
|----------|------|------|----------------|
| `modp2048` | MODP | 2048 | Good (minimum recommended) |
| `modp3072` | MODP | 3072 | Very Good |
| `modp4096` | MODP | 4096 | Excellent |
| `ecp256` | ECP | 256 | Very Good (NIST P-256) |
| `ecp384` | ECP | 384 | Excellent (NIST P-384) |
| `ecp521` | ECP | 521 | Maximum (NIST P-521) |

## PFS Configuration

**Important**: Perfect Forward Secrecy is enabled when `esp_dh_group` is specified.

- `ike_dh_group`: Configures DH for IKE Phase 1
- `esp_dh_group`: Configures DH for ESP Phase 2 (enables PFS)

Both should be set to enable full PFS protection.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0.0 |
| scaleway | >= 2.76.0 |

## License

MIT License