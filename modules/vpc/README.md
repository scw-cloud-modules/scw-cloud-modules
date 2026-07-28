# VPC Module

This Terraform module creates a complete VPC (Virtual Private Cloud) infrastructure on Scaleway with private networks, subnets, and optional routing.

## Features

- Creates VPC with customizable CIDR
- Private networks with IPv4 and/or IPv6 subnets
- Optional public gateway for internet access
- Security group management
- Route table configuration
- Tags for resource organization

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         VPC                                  │
│                    10.0.0.0/16                               │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────┐  │
│  │ Private Network │  │ Private Network │  │   Public    │  │
│  │    10.0.1.0/24  │  │    10.0.2.0/24  │  │  Gateway    │  │
│  │   (Web Tier)    │  │   (App Tier)    │  │  (NAT)      │  │
│  └─────────────────┘  └─────────────────┘  └─────────────┘  │
│                                                              │
│  ┌─────────────────┐  ┌─────────────────┐                   │
│  │ Private Network │  │ Private Network │                   │
│  │    10.0.3.0/24  │  │    10.0.4.0/24  │                   │
│  │   (Data Tier)   │  │   (Management)  │                   │
│  └─────────────────┘  └─────────────────┘                   │
└─────────────────────────────────────────────────────────────┘
```

## Usage

### Basic VPC

```hcl
module "vpc" {
  source = "github.com/hdh/scw-cloud-modules//modules/vpc"

  name       = "my-vpc"
  project_id = var.project_id
  zone       = "fr-par-1"
}
```

### VPC with Multiple Private Networks

```hcl
module "vpc" {
  source = "github.com/hdh/scw-cloud-modules//modules/vpc"

  name       = "production-vpc"
  project_id = var.project_id
  zone       = "fr-par-1"

  # VPC Configuration
  vpc_cidr = "10.0.0.0/16"

  # Private Networks
  private_networks = {
    web = {
      name   = "web-tier"
      subnet = "10.0.1.0/24"
    }
    app = {
      name   = "app-tier"
      subnet = "10.0.2.0/24"
    }
    data = {
      name   = "data-tier"
      subnet = "10.0.3.0/24"
    }
  }

  # Enable Public Gateway for internet access
  enable_public_gateway = true

  tags = {
    Environment = "production"
    Team        = "platform"
  }
}
```

### VPC with Security Groups

```hcl
module "vpc" {
  source = "github.com/hdh/scw-cloud-modules//modules/vpc"

  name       = "secure-vpc"
  project_id = var.project_id
  zone       = "fr-par-1"

  private_networks = {
    web = {
      name   = "web-tier"
      subnet = "10.0.1.0/24"
    }
  }

  # Security Groups
  security_groups = {
    web = {
      name        = "web-sg"
      description = "Security group for web servers"
      inbound_rules = [
        {
          protocol = "TCP"
          port     = 80
          cidr     = "0.0.0.0/0"
        },
        {
          protocol = "TCP"
          port     = 443
          cidr     = "0.0.0.0/0"
        }
      ]
      outbound_rules = [
        {
          protocol = "TCP"
          port     = "all"
          cidr     = "0.0.0.0/0"
        }
      ]
    }
  }

  enable_public_gateway = true
}
```

## Module Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `name` | Name prefix for all resources | `string` | n/a | yes |
| `project_id` | Scaleway project ID | `string` | n/a | yes |
| `zone` | Scaleway zone | `string` | `"fr-par-1"` | no |
| `vpc_cidr` | VPC CIDR block | `string` | `"10.0.0.0/16"` | no |
| `private_networks` | Map of private network configurations | `map(object)` | `{}` | no |
| `enable_public_gateway` | Enable public gateway for NAT | `bool` | `false` | no |
| `gateway_type` | Public gateway type | `string` | `"VPC-GW-S"` | no |
| `security_groups` | Map of security group configurations | `map(object)` | `{}` | no |
| `enable_ipv6` | Enable IPv6 on private networks | `bool` | `false` | no |
| `tags` | Tags for all resources | `map(string)` | `{}` | no |

### Private Network Configuration

```hcl
private_networks = {
  <key> = {
    name        = string  # Network name
    subnet      = string  # IPv4 subnet (e.g., "10.0.1.0/24")
    ipv6_subnet = string  # Optional IPv6 subnet
  }
}
```

### Security Group Configuration

```hcl
security_groups = {
  <key> = {
    name        = string  # Security group name
    description = string  # Description
    inbound_rules = list(object({
      protocol = string  # TCP, UDP, ICMP
      port     = string  # Port number or "all"
      cidr     = string  # Source CIDR
    }))
    outbound_rules = list(object({
      protocol = string
      port     = string
      cidr     = string  # Destination CIDR
    }))
  }
}
```

## Module Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the VPC |
| `vpc_cidr` | CIDR block of the VPC |
| `private_network_ids` | Map of private network IDs |
| `private_network_subnets` | Map of private network subnets |
| `public_gateway_id` | ID of the public gateway (if enabled) |
| `public_gateway_ip` | Public IP of the gateway (if enabled) |
| `security_group_ids` | Map of security group IDs |
| `default_security_group_id` | ID of the default security group |

## Examples

### Example 1: Simple VPC

```hcl
module "simple_vpc" {
  source = "github.com/hdh/scw-cloud-modules//modules/vpc"

  name       = "simple-vpc"
  project_id = var.project_id
  zone       = "fr-par-1"

  vpc_cidr = "10.0.0.0/16"

  private_networks = {
    main = {
      name   = "main-network"
      subnet = "10.0.1.0/24"
    }
  }
}
```

### Example 2: Multi-Tier VPC

```hcl
module "multitier_vpc" {
  source = "github.com/hdh/scw-cloud-modules//modules/vpc"

  name       = "multitier-vpc"
  project_id = var.project_id
  zone       = "fr-par-1"

  vpc_cidr = "10.0.0.0/16"

  private_networks = {
    public = {
      name   = "public-tier"
      subnet = "10.0.1.0/24"
    }
    private = {
      name   = "private-tier"
      subnet = "10.0.2.0/24"
    }
    database = {
      name   = "database-tier"
      subnet = "10.0.3.0/24"
    }
  }

  enable_public_gateway = true
  gateway_type          = "VPC-GW-M"

  security_groups = {
    web = {
      name        = "web-sg"
      description = "Web tier security group"
      inbound_rules = [
        {
          protocol = "TCP"
          port     = "80"
          cidr     = "0.0.0.0/0"
        },
        {
          protocol = "TCP"
          port     = "443"
          cidr     = "0.0.0.0/0"
        }
      ]
      outbound_rules = [
        {
          protocol = "TCP"
          port     = "all"
          cidr     = "0.0.0.0/0"
        }
      ]
    }
    database = {
      name        = "database-sg"
      description = "Database tier security group"
      inbound_rules = [
        {
          protocol = "TCP"
          port     = "3306"
          cidr     = "10.0.0.0/16"
        }
      ]
      outbound_rules = []
    }
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0.0 |
| scaleway | >= 2.76.0 |

## Security Considerations

1. **Network Segmentation**: Use separate private networks for different tiers
2. **Security Groups**: Apply least-privilege access rules
3. **Public Gateway**: Only enable when internet access is required
4. **IPv6**: Consider security implications when enabling IPv6

## Related Modules

- [`s2s-vpn`](../s2s-vpn) - Connect VPC to remote networks via VPN
- [`kapsule`](../kapsule) - Deploy Kubernetes in this VPC
- [`instance`](../instance) - Deploy VMs in this VPC

## License

MIT License