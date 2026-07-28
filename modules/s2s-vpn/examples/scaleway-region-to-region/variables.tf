variable "project_id_fr" {
  description = "Scaleway project ID for France region (fr-par-1)"
  type        = string
}

variable "project_id_nl" {
  description = "Scaleway project ID for Netherlands region (nl-ams-1)"
  type        = string
}

variable "psk" {
  description = "Pre-shared key for IKE authentication"
  type        = string
  sensitive   = true
}

variable "asn_france" {
  description = "BGP ASN for France side"
  type        = number
  default     = 65001
}

variable "asn_netherlands" {
  description = "BGP ASN for Netherlands side"
  type        = number
  default     = 65002
}

variable "ike_dh_group" {
  description = "IKE DH group for PFS"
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
  description = "ESP DH group for PFS"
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