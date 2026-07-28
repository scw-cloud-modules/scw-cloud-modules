# SCW Cloud Modules - Project Boilerplate
# Use this as a starting point for new infrastructure projects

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
# Provider Configuration
# ==============================================================================

provider "scaleway" {
  # Configure via environment variables:
  # - SCW_ACCESS_KEY
  # - SCW_SECRET_KEY
  # - SCW_DEFAULT_PROJECT_ID
  # - SCW_DEFAULT_REGION
  # - SCW_DEFAULT_ZONE
}

# ==============================================================================
# State Backend (Configure for production)
# ==============================================================================

# terraform {
#   backend "s3" {
#     bucket         = "my-terraform-state"
#     key            = "project/terraform.tfstate"
#     region         = "fr-par"
#     endpoint       = "s3.fr-par.scw.cloud"
#     use_path_style = true
#   }
# }

# ==============================================================================
# Variables
# ==============================================================================

variable "project_id" {
  type        = string
  description = "Scaleway project ID"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, production)"
  default     = "dev"
}

variable "region" {
  type        = string
  description = "Scaleway region"
  default     = "fr-par"
}

variable "zone" {
  type        = string
  description = "Scaleway zone"
  default     = "fr-par-1"
}

# ==============================================================================
# VPC Module
# ==============================================================================

module "vpc" {
  source = "../../modules/vpc"

  name       = "${var.environment}-vpc"
  project_id = var.project_id
  region     = var.region

  # Private networks
  private_networks = {
    app = {
      subnet = "10.0.1.0/24"
    }
    db = {
      subnet = "10.0.2.0/24"
    }
  }

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# ==============================================================================
# Example: Add more modules as needed
# ==============================================================================

# module "vpn" {
#   source = "../../modules/s2s-vpn"
#   # ...
# }

# module "kapsule" {
#   source = "../../modules/kapsule"
#   # ...
# }

# ==============================================================================
# Outputs
# ==============================================================================

output "vpc_id" {
  value       = module.vpc.vpc_id
  description = "ID of the created VPC"
}

output "private_network_ids" {
  value       = module.vpc.private_network_ids
  description = "Map of private network IDs"
}