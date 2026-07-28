# Best Practices for SCW Cloud Modules

This document outlines the best practices for developing and using Terraform modules in the SCW Cloud Modules repository.

## Module Design Principles

### 1. Single Responsibility

Each module should do one thing well:
- ✅ `s2s-vpn` - Creates VPN connections
- ✅ `vpc` - Creates VPC and networking
- ❌ `everything` - Don't create monolithic modules

### 2. Sensible Defaults

Provide defaults that work for most cases:
```hcl
variable "zone" {
  type    = string
  default = "fr-par-1"  # Sensible default
}

variable "gateway_type" {
  type    = string
  default = "VGW-S"  # Smallest, cost-effective
}
```

### 3. Enable Security by Default

Security features should be enabled by default:
```hcl
# PFS enabled by default
variable "esp_dh_group" {
  type    = string
  default = "modp2048"  # PFS enabled
}
```

### 4. Use Validation

Validate inputs to catch errors early:
```hcl
variable "gateway_type" {
  type = string
  validation {
    condition     = contains(["VGW-S", "VGW-M", "VGW-L"], var.gateway_type)
    error_message = "Gateway type must be VGW-S, VGW-M, or VGW-L"
  }
}
```

## Naming Conventions

### Resource Naming

Use consistent naming patterns:
```hcl
# Pattern: {module}-{resource-type}-{purpose}
resource "scaleway_vpc" "main" {}
resource "scaleway_vpc_private_network" "main" {}
resource "scaleway_s2s_vpn_gateway" "main" {}
```

### Variable Naming

Use snake_case and descriptive names:
```hcl
# Good
variable "remote_peer_ip" {}
variable "enable_bgp" {}
variable "pre_shared_key" {}

# Avoid
variable "ip" {}
variable "bgp" {}
variable "psk" {}  # Too abbreviated
```

### Output Naming

Match resource naming patterns:
```hcl
output "vpc_id" {}
output "vpn_gateway_id" {}
output "vpn_connection_status" {}
```

## Versioning

### Semantic Versioning

Follow SemVer (MAJOR.MINOR.PATCH):
- **MAJOR**: Breaking changes
- **MINOR**: New features (backward compatible)
- **PATCH**: Bug fixes (backward compatible)

### Version Pinning

Examples should show version pinning:
```hcl
module "vpn" {
  source  = "github.com/hdh/scw-cloud-modules//modules/s2s-vpn?ref=v1.0.0"
}
```

## Documentation

### README Structure

Every module must have a README.md with:
1. Description
2. Usage example
3. Inputs table
4. Outputs table
5. Requirements
6. License

### Example README Template

```markdown
# Module Name

Description of what this module does.

## Usage

```hcl
module "example" {
  source = "github.com/hdh/scw-cloud-modules//modules/module-name"
  # ...
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `name` | Resource name | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| `id` | Resource ID |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0.0 |
| scaleway | >= 2.76.0 |
```

## Security Best Practices

### 1. Sensitive Variables

Mark sensitive data appropriately:
```hcl
variable "pre_shared_key" {
  type      = string
  sensitive = true
}
```

### 2. No Hardcoded Secrets

Never include secrets in code:
```hcl
# ❌ Bad
variable "password" {
  default = "supersecret123"
}

# ✅ Good
variable "password" {
  type      = string
  sensitive = true
}
```

### 3. Use Latest TLS/SSL

When configuring SSL/TLS:
```hcl
# Use TLS 1.2+ minimum
tls_min_version = "TLSv1.2"
```

### 4. Enable Encryption

Enable encryption where available:
```hcl
# Object Storage
encryption = "AES256"

# VPN with PFS
esp_dh_group = "modp2048"
```

## Testing

### 1. Validate Configuration

Run validation before apply:
```bash
terraform validate
terraform fmt -check
tflint
```

### 2. Plan Review

Always review plans:
```bash
terraform plan -out=tfplan
terraform show tfplan
```

### 3. Destroy Testing

Test that resources can be cleanly destroyed:
```bash
terraform destroy
```

## State Management

### 1. Remote State

Use remote state for production:
```hcl
terraform {
  backend "s3" {
    bucket = "my-terraform-state"
    key    = "module/terraform.tfstate"
    region = "fr-par-1"
  }
}
```

### 2. State Locking

Enable state locking to prevent conflicts.

### 3. Separate States

Keep module states separate from usage states.

## Code Style

### 1. Format Consistently

Always run:
```bash
terraform fmt
```

### 2. Use Comments

Comment complex logic:
```hcl
# BGP IPs use link-local range (169.254.0.0/16)
# /30 provides 2 usable IPs for point-to-point
bgp_private_ip = "169.254.10.1/30"
```

### 3. Group Related Resources

Use comment separators:
```hcl
# ==============================================================================
# VPC Resources
# ==============================================================================
resource "scaleway_vpc" "main" {
  # ...
}

# ==============================================================================
# VPN Resources
# ==============================================================================
resource "scaleway_s2s_vpn_gateway" "main" {
  # ...
}
```

## Error Handling

### 1. Graceful Degradation

Design for failure:
```hcl
# Use count for optional resources
resource "scaleway_resource" "optional" {
  count = var.create_optional ? 1 : 0
}
```

### 2. Clear Error Messages

Provide helpful validation messages:
```hcl
validation {
  condition     = var.cidr_block != ""
  error_message = "CIDR block cannot be empty. Please provide a valid CIDR."
}
```

## Performance

### 1. Parallel Resources

Use `depends_on` only when necessary to allow parallel creation.

### 2. Resource Limits

Be aware of Scaleway quotas and limits.

### 3. Cleanup

Ensure all resources can be destroyed cleanly.

## References

- [Terraform Best Practices](https://www.terraform-best-practices.com/)
- [Scaleway Documentation](https://www.scaleway.com/en/docs/)
- [Terraform Style Conventions](https://developer.hashicorp.com/terraform/language/syntax/style)