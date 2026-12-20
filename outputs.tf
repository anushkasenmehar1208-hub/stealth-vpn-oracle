output "server_ip" {
  description = "Your private Oracle Cloud VPN server IP."
  value       = oci_core_instance.vpn_server.public_ip
}

output "qr_setup_page_url" {
  description = "Open this link in your browser ~2 minutes after Apply finishes to scan your QR code or copy your vless:// link. Auto-closes after 30 minutes!"
  value       = "http://${oci_core_instance.vpn_server.public_ip}:${var.setup_page_port}/${random_password.setup_token.result}"
}

output "vpn_port" {
  description = "Camouflaged HTTPS port used by your VPN."
  value       = var.vpn_port
}

output "sni_domain" {
  description = "TLS 1.3 website your VPN traffic blends in with."
  value       = var.sni_domain
}
