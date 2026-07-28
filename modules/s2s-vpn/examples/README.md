# Site-to-Site VPN Module Examples

This directory contains examples for using the Site-to-Site VPN Terraform module.

## Examples

### 1. Basic VPN Connection

Connect to a generic IPsec peer with PFS enabled.

```hcl
provider "scaleway" {
  zone       = "fr-par-1"
  project_id = var.project_id
}

module "basic_vpn" {
  source = "../.."

  name       = "basic-vpn"
  project_id = var.project_id
  zone       = "fr-par-1"

  # Remote peer
  remote_peer_ip = "203.0.113.1"
  remote_asn     = 65000
  pre_shared_key = var.pre_shared_key

  # Networks
  local_subnets  = ["10.0.1.0/24"]
  remote_subnets = ["10.0.0.0/16"]

  # PFS Configuration
  ike_dh_group = "modp2048"
  esp_dh_group = "modp2048"
}

output "vpn_gateway_ip" {
  value = module.basic_vpn.gateway_public_ip
}

output "vpn_connection_id" {
  value = module.basic_vpn.vpn_connection_id
}
```

### 2. AWS Site-to-Site VPN

Connect to AWS with dual tunnel for high availability.

```hcl
provider "scaleway" {
  zone       = "fr-par-1"
  project_id = var.project_id
}

# Create shared VPN Gateway
resource "scaleway_s2s_vpn_gateway" "shared_gw" {
  name               = "aws-vpn-gateway"
  gateway_type       = "VGW-S"
  private_network_id = scaleway_vpc_private_network.main.id
}

# Tunnel 1 (Primary)
module "aws_vpn_tunnel1" {
  source = "../.."

  name              = "aws-vpn-tunnel1"
  project_id        = var.project_id
  zone              = "fr-par-1"

  # Use existing gateway
  existing_gateway_id = scaleway_s2s_vpn_gateway.shared_gw.id

  # AWS VPN Tunnel 1
  remote_peer_ip = "3.248.0.1"
  remote_asn     = 64512
  pre_shared_key = var.aws_psk_tunnel1

  local_subnets  = ["10.0.1.0/24"]
  remote_subnets = ["10.0.0.0/16"]

  # PFS - matches AWS group14
  ike_dh_group = "modp2048"
  esp_dh_group = "modp2048"

  # BGP for Tunnel 1
  bgp_private_ip      = "169.254.0.1/30"
  bgp_peer_private_ip = "169.254.0.2/30"
}

# Tunnel 2 (Backup)
module "aws_vpn_tunnel2" {
  source = "../.."

  name              = "aws-vpn-tunnel2"
  project_id        = var.project_id
  zone              = "fr-par-1"

  # Use same gateway
  existing_gateway_id = scaleway_s2s_vpn_gateway.shared_gw.id

  # AWS VPN Tunnel 2
  remote_peer_ip = "3.248.0.2"
  remote_asn     = 64512
  pre_shared_key = var.aws_psk_tunnel2

  local_subnets  = ["10.0.1.0/24"]
  remote_subnets = ["10.0.0.0/16"]

  # PFS - matches AWS group14
  ike_dh_group = "modp2048"
  esp_dh_group = "modp2048"

  # BGP for Tunnel 2
  bgp_private_ip      = "169.254.1.1/30"
  bgp_peer_private_ip = "169.254.1.2/30"
}

output "tunnel1_status" {
  value = module.aws_vpn_tunnel1.vpn_connection_status
}

output "tunnel2_status" {
  value = module.aws_vpn_tunnel2.vpn_connection_status
}
```

### 3. High Security VPN

Use stronger DH groups for enhanced security.

```hcl
provider "scaleway" {
  zone       = "fr-par-1"
  project_id = var.project_id
}

module "high_security_vpn" {
  source = "../.."

  name       = "secure-vpn"
  project_id = var.project_id
  zone       = "fr-par-1"

  remote_peer_ip = "198.51.100.1"
  remote_asn     = 65000
  pre_shared_key = var.strong_psk

  local_subnets  = ["10.0.1.0/24"]
  remote_subnets = ["192.168.0.0/16"]

  # High Security PFS Configuration
  # Using ECP-384 (NIST P-384) for both phases
  ike_dh_group   = "ecp384"
  esp_dh_group   = "ecp384"
  ike_encryption = "aes256"
  ike_integrity  = "sha384"
  esp_encryption = "aes256"
  esp_integrity  = "sha384"
}

output "pfs_enabled" {
  value = module.high_security_vpn.pfs_enabled
}

output "esp_dh_group" {
  value = module.high_security_vpn.esp_dh_group
}
```

### 4. Using Existing VPC and Network

Attach VPN to existing infrastructure.

```hcl
provider "scaleway" {
  zone       = "fr-par-1"
  project_id = var.project_id
}

# Existing resources
data "scaleway_vpc" "existing" {
  id = "11111111-1111-1111-1111-111111111111"
}

data "scaleway_vpc_private_network" "existing" {
  id = "22222222-2222-2222-2222-222222222222"
}

module "existing_infra_vpn" {
  source = "../.."

  name       = "existing-vpn"
  project_id = var.project_id
  zone       = "fr-par-1"

  # Attach to existing resources
  vpc_id             = data.scaleway_vpc.existing.id
  private_network_id = data.scaleway_vpc_private_network.existing.id

  remote_peer_ip = "203.0.113.1"
  remote_asn     = 65000
  pre_shared_key = var.pre_shared_key

  local_subnets  = ["10.0.1.0/24"]
  remote_subnets = ["10.0.0.0/16"]

  ike_dh_group = "modp2048"
  esp_dh_group = "modp2048"
}
```

## Variables

Create a `terraform.tfvars` file:

```hcl
project_id     = "11111111-1111-1111-1111-111111111111"
pre_shared_key = "your-secure-pre-shared-key-change-me"
aws_psk_tunnel1 = "aws-tunnel1-psk"
aws_psk_tunnel2 = "aws-tunnel2-psk"
```

## Running the Examples

```bash
# Initialize Terraform
terraform init

# Plan the deployment
terraform plan

# Apply the configuration
terraform apply

# Destroy when done
terraform destroy