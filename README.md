# SCW Cloud Modules - Terraform Module Registry

A collection of production-ready Terraform modules for Scaleway cloud infrastructure.

## 📦 Available Modules

### Core Infrastructure

| Module | Version | Description | Status |
|--------|---------|-------------|--------|
| [`s2s-vpn`](./modules/s2s-vpn) | v1.0.0 | Site-to-Site VPN with PFS | ✅ Stable |
| [`vpc`](./modules/vpc) | v1.0.0 | VPC with private networks and routing | 🚧 In Progress |
| [`kapsule`](./modules/kapsule) | v1.0.0 | Managed Kubernetes cluster | 📋 Planned |
| [`instance`](./modules/instance) | v1.0.0 | Virtual machines and instances | 📋 Planned |
| [`load-balancer`](./modules/load-balancer) | v1.0.0 | Load Balancer with SSL termination | 📋 Planned |
| [`object-storage`](./modules/object-storage) | v1.0.0 | S3-compatible object storage | 📋 Planned |

### Data & Storage

| Module | Version | Description | Status |
|--------|---------|-------------|--------|
| [`documentdb`](./modules/documentdb) | v1.0.0 | Managed MongoDB | 📋 Planned |
| [`mysql`](./modules/mysql) | v1.0.0 | Managed MySQL database | 📋 Planned |
| [`redis`](./modules/redis) | v1.0.0 | Managed Redis cluster | 📋 Planned |
| [`secret-manager`](./modules/secret-manager) | v1.0.0 | Secrets storage and rotation | 📋 Planned |

### Networking

| Module | Version | Description | Status |
|--------|---------|-------------|--------|
| [`public-gateway`](./modules/public-gateway) | v1.0.0 | NAT gateway and IP masquerading | 📋 Planned |
| [`vpc-peering`](./modules/vpc-peering) | v1.0.0 | VPC peering connections | 📋 Planned |
| [`dns`](./modules/dns) | v1.0.0 | DNS zones and records | 📋 Planned |

### Security

| Module | Version | Description | Status |
|--------|---------|-------------|--------|
| [`iam-policy`](./modules/iam-policy) | v1.0.0 | IAM policies and groups | 📋 Planned |
| [`security-group`](./modules/security-group) | v1.0.0 | Security group templates | 📋 Planned |

### Observability

| Module | Version | Description | Status |
|--------|---------|-------------|--------|
| [`cockpit`](./modules/cockpit) | v1.0.0 | Monitoring and alerting | 📋 Planned |
| [`logs`](./modules/logs) | v1.0.0 | Log management and retention | 📋 Planned |

## 🚀 Quick Start

### Using a Module

```hcl
module "vpn" {
  source = "github.com/hdh/scw-cloud-modules//modules/s2s-vpn"

  name           = "my-vpn"
  project_id     = var.project_id
  zone           = "fr-par-1"
  remote_peer_ip = "203.0.113.1"
  pre_shared_key = var.psk
  
  local_subnets  = ["10.0.1.0/24"]
  remote_subnets = ["10.0.0.0/16"]
}
```

### Pinning to a Version

```hcl
module "vpn" {
  source  = "github.com/hdh/scw-cloud-modules//modules/s2s-vpn?ref=v1.0.0"
  # ...
}
```

## 🔧 Environment Variables

### Scaleway Configuration

The following environment variables are used to configure Scaleway authentication:

| Variable | Description | Default |
|----------|-------------|---------|
| `SCW_ACCESS_KEY` | Scaleway access key | - |
| `SCW_SECRET_KEY` | Scaleway secret key | - |
| `SCW_DEFAULT_PROJECT_ID` | Default project ID | - |
| `SCW_DEFAULT_REGION` | Default region | `fr-par` |
| `SCW_DEFAULT_ZONE` | Default zone | `fr-par-1` |

### Terraform Configuration

| Variable | Description | Default |
|----------|-------------|---------|
| `TF_VAR_project_id` | Project ID for Terraform | - |
| `TF_VAR_region` | Region for Terraform | `fr-par` |
| `TF_VAR_zone` | Zone for Terraform | `fr-par-1` |

### Best Practices

- **Never hardcode credentials** in your Terraform files
- Use environment variables or a secrets manager for sensitive values
- Set `SCW_ENV_FILE` to specify a custom environment file path
- Use `.terraformrc` or `credentials.tfrc.json` for provider credentials

## 📁 Repository Structure

```
scw-cloud-modules/
├── modules/                  # All Terraform modules
│   ├── s2s-vpn/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── README.md
│   │   └── examples/
│   ├── vpc/
│   ├── kapsule/
│   └── ...
├── examples/                 # Usage examples for each module
│   ├── s2s-vpn/
│   │   ├── basic/
│   │   │   └── main.tf
│   │   └── aws-peering/
│   │       └── main.tf
│   └── ...
├── templates/                # Project templates
│   └── project-boilerplate/
│       └── main.tf
├── docs/                     # Documentation
│   ├── best-practices.md
│   └── contributing.md
├── scripts/                  # Utility scripts
│   ├── validate.sh           # Validate all modules
│   └── release.sh            # Create releases
├── .github/                  # GitHub configuration
│   ├── workflows/
│   │   ├── terraform-validate.yml
│   │   └── release.yml
│   ├── CODEOWNERS
│   └── branch-protection.md
├── .tflint.hcl               # TFLint configuration
├── .gitignore
└── LICENSE
```

## ⚙ Requirements

- Terraform >= 1.0.0
- Scaleway Provider >= 2.76.0

## 📖 Documentation

- [Module Development Guide](./docs/module-development.md)
- [Best Practices](./docs/best-practices.md)
- [Contributing Guide](./docs/contributing.md)
- [Release Process](./docs/release.md)

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guide](./docs/contributing.md) for details.

## 📄 License

MIT License - see [LICENSE](./LICENSE) for details.

## 📞 Support

- GitHub Issues: Report bugs and feature requests
- Documentation: Browse docs/ directory
- Examples: Check examples/ for working configurations

---

**Built with ❤️ for Scaleway Cloud**