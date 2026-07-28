scw cockpit
This API allows you to manage your Scaleway Cockpit, for storing and visualizing metrics and logs.

USAGE:
  /scw cockpit <command>

AVAILABLE COMMANDS:
  alert-manager      Alerting management commands
  config             Config management commands
  contact-point      Contact point management commands
  data-source        Datasource management commands
  grafana            Grafana user management commands
  grafana-user       Grafana user management commands
  managed-alerts     Managed alerts management commands
  plan               Pricing plans management commands
  product-dashboards Product dashboards management commands
  test-alert         Test alert management commands
  token              Token management commands
  usage-overview     Usage overview management commands

FLAGS:
  -h, --help                help for cockpit
      --list-sub-commands   List all subcommands

GLOBAL FLAGS:
  -c, --config string    The path to the config file
  -D, --debug            Enable debug mode
  -o, --output string    Output format: json or human, see 'scw help output' for more info (default "human")
  -p, --profile string   The config profile to use

Use "/scw cockpit [command] --help" for more information about a command.# Variables for Basic S2S VPN Example

# Scaleway Configuration
variable "scaleway_project_id" {
  type        = string
  description = "Scaleway project ID"
}

variable "scaleway_zone" {
  type        = string
  description = "Scaleway zone (e.g., fr-par-1)"
  default     = "fr-par-1"
}

# VPN Configuration
variable "remote_peer_ip" {
  type        = string
  description = "Public IP of the remote peer (on-premises gateway)"
}

variable "pre_shared_key" {
  type        = string
  description = "Pre-shared key for VPN authentication"
  sensitive   = true
}

variable "remote_asn" {
  type        = number
  description = "ASN of the remote peer (default: 65000)"
  default     = 65000
}

# Network Configuration
variable "local_subnets" {
  type        = list(string)
  description = "Local subnets to expose over VPN"
  default     = ["10.0.1.0/24"]
}

variable "remote_subnets" {
  type        = list(string)
  description = "Remote subnets accessible over VPN"
  default     = ["192.168.1.0/24"]
}

# Gateway Configuration
variable "gateway_type" {
  type        = string
  description = "VPN gateway type (VGW-S, VGW-M, VGW-L, VGW-XL)"
  default     = "VGW-S"
}

# VPN Connection Settings
variable "initiation_policy" {
  type        = string
  description = "VPN initiation policy (on_demand or always_on)"
  default     = "on_demand"
}

variable "enable_bgp" {
  type        = bool
  description = "Enable BGP for dynamic routing"
  default     = false
}

variable "enable_route_propagation" {
  type        = bool
  description = "Enable automatic route propagation"
  default     = true
}

# BGP Configuration (if enabled)
variable "bgp_private_ip" {
  type        = string
  description = "BGP private IP for local side"
  default     = "169.254.0.1"
}

variable "bgp_peer_private_ip" {
  type        = string
  description = "BGP private IP for peer side"
  default     = "169.254.0.2"
}

# IKE/IPsec Configuration
variable "ike_encryption" {
  type        = string
  description = "IKE encryption algorithm"
  default     = "aes-256-gcm"
}

variable "ike_integrity" {
  type        = string
  description = "IKE integrity algorithm"
  default     = "sha384"
}

variable "ike_dh_group" {
  type        = string
  description = "IKE DH group"
  default     = "group20"
}

variable "esp_encryption" {
  type        = string
  description = "ESP encryption algorithm"
  default     = "aes-256-gcm"
}

variable "esp_integrity" {
  type        = string
  description = "ESP integrity algorithm"
  default     = "sha384"
}

variable "esp_dh_group" {
  type        = string
  description = "ESP DH group (PFS)"
  default     = "group20"
}

# Tags
variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
  default = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}

# Logging Configuration
variable "log_level" {
  type        = string
  description = "Terraform log level (TRACE, DEBUG, INFO, WARN, ERROR)"
  default     = "INFO"
}

variable "enable_detailed_logs" {
  type        = bool
  description = "Enable detailed provider logs"
  default     = false
}