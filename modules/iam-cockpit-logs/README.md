# IAM Cockpit Logs Module

This Terraform module creates IAM resources for secure access to Scaleway Cockpit logs. It creates:

- An IAM Application scoped for logs access
- An IAM Policy with read-only Cockpit permissions
- An API Key attached to the application

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    IAM Application                          │
│                    (cockpit-logs-access)                    │
│                                                             │
│  ┌─────────────────┐     ┌─────────────────────────────┐   │
│  │  IAM Policy     │     │      API Key                │   │
│  │  (read-only)    │────▶│  - Access Key (public)      │   │
│  │                 │     │  - Secret Key (private)     │   │
│  │  Scope:         │     └─────────────────────────────┘   │
│  │  - Project IDs  │                                        │
│  └─────────────────┘                                        │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
              ┌───────────────────────────────┐
              │   Scaleway Cockpit Logs API   │
              │   fr-par / nl-ams / pl-waw    │
              └───────────────────────────────┘
```

## Usage

### Basic Usage

```hcl
module "cockpit_logs_iam" {
  source = "./modules/iam-cockpit-logs"

  # Default project for logs access
  default_project_id = "<project-id>"

  # Scope to specific projects
  project_ids = [
    "<project-id>",
    "ec2fccc4-a4ea-4abc-b24f-4563a536dce5"
  ]
}

# Outputs
output "api_key_access_key" {
  value     = module.cockpit_logs_iam.api_key_access_key
  sensitive = false
}

output "api_key_secret_key" {
  value     = module.cockpit_logs_iam.api_key_secret_key
  sensitive = true
}
```

### With Custom Policy

```hcl
module "cockpit_logs_iam" {
  source = "./modules/iam-cockpit-logs"

  default_project_id = "<project-id>"
  project_ids        = ["<project-id>"]

  # Use custom policy for more granular control
  use_custom_policy = true

  # Custom naming
  application_name        = "my-logs-app"
  application_description = "Custom logs access application"

  # API key with expiration
  api_key_expires_at = "2027-12-31T23:59:59Z"

  # Tags
  tags = {
    Environment = "production"
    Team        = "platform"
  }
}
```

## Examples

See the `examples/iam-cockpit-logs/` directory for complete working examples.

## Outputs

| Name | Description |
|------|-------------|
| `application_id` | ID of the created IAM application |
| `application_name` | Name of the IAM application |
| `policy_id` | ID of the IAM policy |
| `api_key_access_key` | Public access key (non-sensitive) |
| `api_key_secret_key` | Secret key (sensitive - store securely!) |
| `api_key_id` | ID of the API key |
| `api_key_created_at` | Creation timestamp |
| `api_key_expires_at` | Expiration timestamp |
| `logs_endpoint_fr_par` | Logs endpoint for France region |
| `logs_endpoint_nl_ams` | Logs endpoint for Netherlands region |
| `logs_endpoint_pl_waw` | Logs endpoint for Poland region |

## Security Best Practices

1. **Store Secret Key Securely**: The `api_key_secret_key` output is marked as sensitive. Store it in:
   - A secrets manager (e.g., Scaleway Secret Manager)
   - Environment variables (never commit to git)
   - Terraform Cloud/Enterprise variables

2. **Set Expiration**: Always set `api_key_expires_at` for production use

3. **Least Privilege**: This module creates read-only access by default

4. **Scope to Projects**: Always specify `project_ids` to limit access scope

5. **Rotate Keys**: Periodically rotate API keys by destroying and recreating

## Querying Logs

After creating the IAM resources, use the credentials to query logs:

### Using Environment Variables

```bash
export SCW_ACCESS_KEY="<access_key_from_output>"
export SCW_SECRET_KEY="<secret_key_from_output>"
export SCW_DEFAULT_PROJECT_ID="<project-id>"
```

### Using Scaleway CLI

```bash
# List data sources
scw cockpit data-source list project-id=<project-id>

# Query logs
scw cockpit log query project-id=<project-id> \
  query='{app="myapp"}'
```

### Using curl

```bash
# Get a token first
TOKEN=$(scw iam token create --type=token -o json | jq -r '.access_key')

# Query Loki API
curl -H "X-Scope-OrgID: <orga-id>" \
     -H "Authorization: Bearer ${TOKEN}" \
        "https://XXXXXX-XXXX-XXX-XXXX-XXXXXXX.logs.cockpit.fr-par.scw.cloud/loki/api/v1/query_range?query={app=\"myapp\"}"

```

## Available Regions

| Region | Code | Endpoint |
|--------|------|----------|
| France (Paris) | fr-par | `{project-id}.logs.cockpit.fr-par.scw.cloud` |
| Netherlands (Amsterdam) | nl-ams | `{project-id}.logs.cockpit.nl-ams.scw.cloud` |
| Poland (Warsaw) | pl-waw | `{project-id}.logs.cockpit.pl-waw.scw.cloud` |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0.0 |
| scaleway | >= 2.76.0 |

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `application_name` | Name of the IAM application | `string` | `"cockpit-logs-access"` |
| `application_description` | Description of the IAM application | `string` | `"Application for Scaleway Cockpit logs access"` |
| `default_project_id` | Default project ID for the API key | `string` | `null` |
| `project_ids` | List of project IDs to scope the policy | `list(string)` | `[]` |
| `use_custom_policy` | Use custom policy instead of managed | `bool` | `false` |
| `api_key_expires_at` | API key expiration (RFC3339) | `string` | `null` |
| `tags` | Tags to apply to resources | `map(string)` | `{}` |