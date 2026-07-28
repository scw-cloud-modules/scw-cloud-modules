# Site-to-Site VPN - Netherlands (nl-ams) Region

This example demonstrates how to create a Site-to-Site VPN connection in the **Netherlands (nl-ams)** region as an alternative to the France (fr-par) region.

## Why Use a Different Region?

- **Redundancy**: Deploy VPN gateways in multiple regions for high availability
- **Latency**: Choose the region closest to your on-premises location
- **Compliance**: Meet data residency requirements
- **Disaster Recovery**: Maintain connectivity if one region experiences issues

## Scaleway Cockpit Regions

Scaleway Cockpit logs are available in the following regions:

| Region Code | Location | Endpoint Format |
|-------------|----------|-----------------|
| `fr-par` | France, Paris | `{project-id}.logs.cockpit.fr-par.scw.cloud` |
| `nl-ams` | Netherlands, Amsterdam | `{project-id}.logs.cockpit.nl-ams.scw.cloud` |
| `pl-waw` | Poland, Warsaw | `{project-id}.logs.cockpit.pl-waw.scw.cloud` |

## Important Note About Logs Access

**Scaleway Cockpit logs endpoints are accessible via the public internet** and do NOT require a VPN connection. You only need proper authentication via:

1. Scaleway IAM API key
2. Bearer token in the `Authorization` header
3. `X-Scope-OrgID` header with your project ID

## Prerequisites

- Terraform >= 1.0.0
- Scaleway account with API credentials
- Scaleway CLI (`scw`) configured (optional but recommended)

## Quick Start

### 1. Configure Scaleway Credentials

Set your Scaleway credentials as environment variables:

```bash
export SCW_ACCESS_KEY="your_access_key"
export SCW_SECRET_KEY="your_secret_key"
export SCW_DEFAULT_PROJECT_ID="your_project_id"
```

Or configure via Scaleway CLI:

```bash
scw init
```

### 2. Prepare Terraform Variables

```bash
cd examples/s2s-vpn/nl-ams-basic
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your values:

```hcl
scaleway_project_id = "your-project-id"
scaleway_zone       = "nl-ams-1"  # or nl-ams-2
remote_peer_ip      = "your-onprem-public-ip"
pre_shared_key      = "your-secure-psk"
```

### 3. Initialize and Deploy

```bash
terraform init
terraform plan
terraform apply
```

### 4. Verify VPN Connection

```bash
# Check VPN connection status
terraform output vpn_connection_status

# Get VPN gateway ID
terraform output vpn_gateway_id

# Check status via Scaleway CLI
scw vpc-gateway vpn-connection get <vpn-connection-id>
```

## Testing Logs Connectivity

Use the provided test script to verify connectivity to Scaleway Cockpit logs:

```bash
# From the basic example directory
./test-logs-connection.sh
```

Or manually test with curl:

```bash
# Test basic connectivity (should return 401/403/404 - server is reachable)
curl -I "https://XXXXXX-XXXX-XXX-XXXX-XXXXXXX.logs.cockpit.fr-par.scw.cloud/loki/api/v1/query_range?query={app=\"myapp\"}"
"

# Query logs with authentication
TOKEN=$(scw iam token create --type=token -o json | jq -r '.access_key')
curl -H "X-Scope-OrgID: <project-id>" \
     -H "Authorization: Bearer ${TOKEN}" \
     "https://XXXXXX-XXXX-XXX-XXXX-XXXXXXX.logs.cockpit.fr-par.scw.cloud/loki/api/v1/query_range?query={app=\"myapp\"}"
```

## Troubleshooting VPN Connection Status "down"

If your VPN connection shows status "down":

1. **Check Remote Peer IP**: Ensure the `remote_peer_ip` is your actual on-premises gateway public IP

2. **Verify Pre-Shared Key**: Both sides must use the same PSK

3. **Check IKE/IPsec Settings**: Ensure matching encryption and integrity algorithms

4. **Firewall Rules**: Ensure UDP ports 500 and 4500 are open on both sides

5. **Initiation Policy**: 
   - `customer_gateway`: On-premises must initiate the connection
   - `vpn_gateway`: Scaleway initiates the connection

6. **Check NAT-T**: If behind NAT, ensure NAT-T is enabled

## Multi-Region VPN Setup

For high availability, consider deploying VPN gateways in multiple regions:

```
on-premises ─┬─ fr-par VPN ── Scaleway Resources
             └─ nl-ams VPN ── Scaleway Resources
```

See also:
- `examples/s2s-vpn/basic/` - France (fr-par) region example
- `examples/s2s-vpn/aws-peering/` - AWS VPC peering example

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

## Additional Resources

- [Scaleway VPC Gateway Documentation](https://www.scaleway.com/en/docs/network/vpc-gateway/)
- [Scaleway Cockpit Documentation](https://www.scaleway.com/en/docs/observability/cockpit/)
- [Scaleway CLI Documentation](https://github.com/scaleway/scaleway-cli)