# Basic Site-to-Site VPN Example

This example demonstrates how to create a basic Site-to-Site VPN connection between Scaleway and an on-premises network using the `s2s-vpn` module.

## Prerequisites

- Terraform >= 1.0.0
- Scaleway account with API credentials
- Scaleway CLI (`scw`) configured (optional, for authentication)

## Quick Start

### 1. Configure Scaleway Authentication

Set up your Scaleway credentials using one of these methods:

**Method A: Using environment variables**
```bash
# Linux/Mac
export SCWAY_ACCESS_KEY="your_access_key"
export SCWAY_SECRET_KEY="your_secret_key"

# Windows PowerShell
$env:SCWAY_ACCESS_KEY="your_access_key"
$env:SCWAY_SECRET_KEY="your_secret_key"
```

**Method B: Using Scaleway CLI**
```bash
scw init
```

### 1b. Check Scaleway Cockpit (Optional)

You can check your Scaleway Cockpit status using the helper script:

**PowerShell:**
```powershell
.\run.ps1 cockpit
```

This will display:
- Cockpit data sources
- Contact points
- Available pricing plans

### 2. Prepare Configuration

```bash
# Navigate to the example directory
cd examples/s2s-vpn/basic

# Copy the example variables file
cp terraform.tfvars.example terraform.tfvars

# Generate a secure pre-shared key (PowerShell)
.\generate-psk.ps1

# Generate a secure pre-shared key (Linux/Mac)
./generate-psk.sh

# Edit terraform.tfvars with your values and the generated PSK
# IMPORTANT: Never commit terraform.tfvars to git (contains secrets!)
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Plan and Apply

```bash
# Review the plan
terraform plan

# Apply the configuration
terraform apply
```

### 5. View Outputs

After successful deployment, you'll see outputs like:
```
vpn_gateway_id          = "vpn-xxx"
vpn_gateway_public_ip   = "x.x.x.x"
private_network_id      = "pn-xxx"
vpc_id                  = "vpc-xxx"
```

## Log Levels

Terraform logging is controlled via the `TF_LOG` environment variable. Available log levels (from most to least verbose):

| Level   | Description                                    |
|---------|------------------------------------------------|
| TRACE   | Most verbose, includes all DEBUG info + details|
| DEBUG   | Detailed debugging information                 |
| INFO    | General information (recommended for normal use)|
| WARN    | Warnings only                                  |
| ERROR   | Errors only                                    |

### Setting Log Level

**Linux/Mac:**
```bash
# Set log level
export TF_LOG=DEBUG

# Optional: Save logs to a file
export TF_LOG_PATH=terraform.log

# Run terraform
terraform apply
```

**Windows PowerShell:**
```powershell
# Set log level
$env:TF_LOG="DEBUG"

# Optional: Save logs to a file
$env:TF_LOG_PATH="terraform.log"

# Run terraform
terraform apply
```

**Windows CMD:**
```cmd
set TF_LOG=DEBUG
set TF_LOG_PATH=terraform.log
terraform apply
```

### Example: Running with Detailed Logs

```bash
# For detailed debugging
export TF_LOG=TRACE
export TF_LOG_PATH=terraform-debug.log
terraform apply

# For normal operation
export TF_LOG=INFO
terraform apply

# For production (errors only)
export TF_LOG=ERROR
terraform apply
```

### Provider-Specific Logs

For even more detailed logs from the Scaleway provider, you can use:

```bash
# Enable provider debugging
export TF_LOG_PROVIDER=DEBUG
export TF_LOG=DEBUG
```

## Configuration Variables

| Variable               | Description                          | Default          |
|------------------------|--------------------------------------|------------------|
| `scaleway_project_id`  | Scaleway project ID                  | (required)       |
| `scaleway_zone`        | Scaleway zone                        | `fr-par-1`       |
| `remote_peer_ip`       | Public IP of remote VPN gateway      | (required)       |
| `pre_shared_key`       | VPN pre-shared key                   | (required)       |
| `remote_asn`           | ASN of remote peer                   | `65000`          |
| `local_subnets`        | Local subnets to expose              | `["10.0.1.0/24"]`|
| `remote_subnets`       | Remote subnets to access             | `["192.168.1.0/24"]`|
| `gateway_type`         | Gateway size (VGW-S/M/L/XL)          | `VGW-S`          |
| `initiation_policy`    | Connection initiation                | `on_demand`      |
| `enable_bgp`           | Enable BGP routing                   | `false`          |
| `enable_route_propagation` | Auto-propagate routes           | `true`           |

## Cleanup

To destroy all resources created by this example:

```bash
terraform destroy
```

## Security Notes

- Never commit `terraform.tfvars` with real credentials to version control
- Use strong pre-shared keys (at least 32 random characters)
- Consider using a secrets manager for production deployments
- The `.gitignore` file in the root directory helps prevent accidental commits of sensitive files

## Troubleshooting

### Common Issues

1. **Authentication Error**: Ensure your Scaleway credentials are properly configured
2. **VPN Connection Fails**: Verify the remote peer IP is reachable and properly configured
3. **Route Issues**: Check that local and remote subnets don't overlap

### Getting Help

Check the logs for detailed error messages:
```bash
export TF_LOG=DEBUG
terraform apply 2>&1 | tee terraform.log