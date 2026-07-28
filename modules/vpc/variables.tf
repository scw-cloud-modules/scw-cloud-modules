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

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "private_networks" {
  description = "Map of private network configurations"
  type = map(object({
    name        = string
    subnet      = string
    ipv6_subnet = optional(string)
  }))
  default = {}
}

variable "enable_public_gateway" {
  description = "Enable public gateway for NAT/internet access"
  type        = bool
  default     = false
}

variable "gateway_type" {
  description = "Public gateway type (VPC-GW-S, VPC-GW-M, VPC-GW-L)"
  type        = string
  default     = "VPC-GW-S"

  validation {
    condition     = contains(["VPC-GW-S", "VPC-GW-M", "VPC-GW-L"], var.gateway_type)
    error_message = "Gateway type must be one of: VPC-GW-S, VPC-GW-M, VPC-GW-L"
  }
}

variable "security_groups" {
  description = "Map of security group configurations"
  type = map(object({
    name        = string
    description = string
    inbound_rules = list(object({
      protocol = string
      port     = string
      cidr     = string
    }))
    outbound_rules = list(object({
      protocol = string
      port     = string
      cidr     = string
    }))
  }))
  default = {}
}

variable "enable_ipv6" {
  description = "Enable IPv6 on private networks"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}