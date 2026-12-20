variable "tenancy_ocid" {
  type        = string
  description = "Oracle Cloud Tenancy OCID (auto-filled by Resource Manager)."
}

variable "region" {
  type        = string
  description = "Oracle Cloud Region (auto-filled by Resource Manager)."
}

variable "compartment_ocid" {
  type        = string
  description = "Compartment where the VPN server will be created."
}

variable "instance_name" {
  type        = string
  default     = "stealth-vpn"
  description = "Display name for your VPN server."
}

variable "instance_shape" {
  type        = string
  default     = "VM.Standard.E2.1.Micro"
  description = "Always Free AMD micro shape (1 OCPU, 1 GB RAM)."
}

variable "sni_domain" {
  type        = string
  default     = "www.microsoft.com"
  description = "TLS 1.3 website to blend in with (must support TLS 1.3 & HTTP/2)."
}

variable "vpn_port" {
  type        = number
  default     = 443
  description = "VPN port (443 is recommended so it looks like normal HTTPS traffic)."
}

variable "setup_page_port" {
  type        = number
  default     = 8080
  description = "Temporary port for the one-time QR code setup page (auto-closes after 30 minutes)."
}
