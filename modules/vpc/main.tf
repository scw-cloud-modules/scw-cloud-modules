terraform {
  required_version = ">= 1.0.0"

  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = ">= 2.76.0"
    }
  }
}

# ==============================================================================
# VPC
# ==============================================================================
resource "scaleway_vpc" "main" {
  name       = var.name
  project_id = var.project_id
}

# ==============================================================================
# Private Networks
# ==============================================================================
resource "scaleway_vpc_private_network" "main" {
  for_each = var.private_networks

  name       = "${var.name}-${each.value.name}"
  vpc_id     = scaleway_vpc.main.id
  project_id = var.project_id

  # IPv4 Subnet
  ipv4_subnet {
    subnet = each.value.subnet
  }

  # IPv6 Subnet (optional)
  dynamic "ipv6_subnet" {
    for_each = var.enable_ipv6 && each.value.ipv6_subnet != null ? [each.value.ipv6_subnet] : []
    content {
      subnet = ipv6_subnet.value
    }
  }
}

# ==============================================================================
# Public Gateway (optional)
# ==============================================================================
resource "scaleway_vpc_public_gateway" "main" {
  count = var.enable_public_gateway ? 1 : 0

  name       = "${var.name}-gateway"
  type       = var.gateway_type
  project_id = var.project_id
}

resource "scaleway_vpc_public_gateway_network" "main" {
  count = var.enable_public_gateway ? 1 : 0

  gateway_id   = scaleway_vpc_public_gateway.main[0].id
  private_network_id = scaleway_vpc_private_network.main["public"] != null ? scaleway_vpc_private_network.main["public"].id : scaleway_vpc_private_network.main[keys(var.private_networks)[0]].id
  enable_masquerade = true
}

# ==============================================================================
# Security Groups
# ==============================================================================
resource "scaleway_instance_security_group" "main" {
  for_each = var.security_groups

  name        = "${var.name}-${each.value.name}"
  description = each.value.description
  project_id  = var.project_id

  # Inbound Rules
  dynamic "inbound_rule" {
    for_each = each.value.inbound_rules
    content {
      action = "accept"
      protocol = inbound_rule.value.protocol
      port     = inbound_rule.value.port != "all" ? inbound_rule.value.port : null
      ip_range = inbound_rule.value.cidr
    }
  }

  # Outbound Rules
  dynamic "outbound_rule" {
    for_each = each.value.outbound_rules
    content {
      action = "accept"
      protocol = outbound_rule.value.protocol
      port     = outbound_rule.value.port != "all" ? outbound_rule.value.port : null
      ip_range = outbound_rule.value.cidr
    }
  }

  # Default policies
  inbound_default_policy  = "drop"
  outbound_default_policy = "accept"
}

# Default security group
resource "scaleway_instance_security_group" "default" {
  name        = "${var.name}-default-sg"
  description = "Default security group for ${var.name}"
  project_id  = var.project_id

  inbound_default_policy  = "drop"
  outbound_default_policy = "accept"
}