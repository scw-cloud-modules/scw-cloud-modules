# TFLint Configuration for SCW Cloud Modules
# https://github.com/terraform-linters/tflint

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "scaleway" {
  enabled = true
  source  = "github.com/scaleway/tflint-plugin-scaleway"
  version = "0.3.0"
}

# ==============================================================================
# Rules
# ==============================================================================

rule "terraform_required_version" {
  enabled = true
}

rule "terraform_required_providers" {
  enabled = true
}

rule "terraform_unused_declarations" {
  enabled = true
}

rule "terraform_unused_required_providers" {
  enabled = true
}

rule "terraform_standard_module_structure" {
  enabled = true
}

rule "terraform_deprecated_index" {
  enabled = true
}

rule "terraform_deprecated_interpolation" {
  enabled = true
}

rule "terraform_documented_outputs" {
  enabled = true
}

rule "terraform_documented_variables" {
  enabled = true
}

rule "terraform_typed_variables" {
  enabled = true
}

rule "terraform_naming_convention" {
  enabled = true
  format  = "snake_case"
}

rule "terraform_workspace_remote" {
  enabled = true
}

# ==============================================================================
# Scaleway Specific Rules
# ==============================================================================

rule "scaleway_instance_server_type" {
  enabled = true
}

rule "scaleway_s3_bucket_versioning" {
  enabled = true
}

# ==============================================================================
# Custom Rules
# ==============================================================================

# Require tags on all resources
rule "terraform_tags_required" {
  enabled = false # Enable if you want to enforce tags
}

# ==============================================================================
# Variables
# ==============================================================================

variable "project_id" {
  default = ""
}

variable "region" {
  default = "fr-par"
}

variable "zone" {
  default = "fr-par-1"
}