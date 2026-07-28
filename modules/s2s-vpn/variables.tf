variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "project_id" {
  description = "Scaleway project ID"
  type        = string
}

variable "zone" {
  description = "Scaleway zone"
  type        = string
  default     = "fr-par-1"
}

variable "remote_peer_ip" {
  description = "Public IP of the remote VPN gateway"
  type        = string
}

variable "remote_asn" {
  description = "BGP ASN of the remote peer"
  type        = number
  default     = 65000
}

variable "pre_shared_key" {
  description = "Pre-shared key for IKE authentication"
  type        = string
  sensitive   = true
}

variable "local_subnets" {
  description = "Local subnets to advertise to the remote peer"
  type        = list(string)
}

variable "remote_subnets" {
  description = "Remote subnets to accept routes from"
  type        = list(string)
}

variable "vpc_id" {
  description = "Existing VPC ID to attach to. If null, a new VPC will be created"
  type        = string
  default     = null
}

variable "private_network_id" {
  description = "Existing Private Network ID. If null, a new one will be created"
  type        = string
  default     = null
}

variable "existing_gateway_id" {
  description = "Existing VPN Gateway ID (for dual tunnel HA). If null, a new gateway will be created"
  type        = string
  default     = null
}

variable "gateway_type" {
  description = "VPN Gateway type (VGW-S, VGW-M, VGW-L)"
  type        = string
  default     = "VGW-S"

  validation {
    condition     = contains(["VGW-S", "VGW-M", "VGW-L"], var.gateway_type)
    error_message = "Gateway type must be one of: VGW-S, VGW-M, VGW-L"
  }
}

variable "ike_dh_group" {
  description = "IKE DH group for Phase 1 key exchange"
  type        = string
  default     = "modp2048"

  validation {
    condition = contains([
      "modp2048", "modp3072", "modp4096", "modp6144", "modp8192",
      "ecp256", "ecp384", "ecp521"
    ], var.ike_dh_group)
    error_message = "Invalid IKE DH group. Must be one of: modp2048, modp3072, modp4096, modp6144, modp8192, ecp256, ecp384, ecp521"
  }
}

variable "esp_dh_group" {
  description = "ESP DH group for Phase 2 key exchange (PFS). Set to enable Perfect Forward Secrecy"
  type        = string
  default     = "modp2048"

  validation {
    condition = contains([
      "modp2048", "modp3072", "modp4096", "modp6144", "modp8192",
      "ecp256", "ecp384", "ecp521"
    ], var.esp_dh_group)
    error_message = "Invalid ESP DH group. Must be one of: modp2048, modp3072, modp4096, modp6144, modp8192, ecp256, ecp384, ecp521"
  }
}

variable "ike_encryption" {
  description = "IKE encryption algorithm"
  type        = string
  default     = "aes256"
}

variable "ike_integrity" {
  description = "IKE integrity algorithm"
  type        = string
  default     = "sha256"
}

variable "esp_encryption" {
  description = "ESP encryption algorithm"
  type        = string
  default     = "aes256"
}

variable "esp_integrity" {
  description = "ESP integrity algorithm"
  type        = string
  default     = "sha256"
}

variable "enable_bgp" {
  description = "Enable BGP routing"
  type        = bool
  default     = true
}

variable "bgp_private_ip" {
  description = "BGP private IP for local side"
  type        = string
  default     = "169.254.0.1/30"
}

variable "bgp_peer_private_ip" {
  description = "BGP private IP for remote peer"
  type        = string
  default     = "169.254.0.2/30"
}

variable "initiation_policy" {
  description = "Who initiates the VPN connection (customer_gateway or vpn_gateway)"
  type        = string
  default     = "customer_gateway"

  validation {
    condition     = contains(["customer_gateway", "vpn_gateway"], var.initiation_policy)
    error_message = "Initiation policy must be one of: customer_gateway, vpn_gateway"
  }
}

variable "enable_route_propagation" {
  description = "Enable automatic route propagation"
  type        = bool
  default     = true
}

variable "prefix_filter_in" {
  description = "Routes accepted from remote peer (prefix_filter_in)"
  type        = list(string)
  default     = []
}

variable "prefix_filter_out" {
  description = "Routes advertised to remote peer (prefix_filter_out)"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}