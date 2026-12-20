resource "oci_core_vcn" "vpn_vcn" {
  compartment_id = var.compartment_ocid
  display_name   = "${var.instance_name}-vcn"
  cidr_blocks    = ["10.0.0.0/16"]
  dns_label      = "stealthvpn"
}

resource "oci_core_internet_gateway" "vpn_igw" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.vpn_vcn.id
  display_name   = "${var.instance_name}-igw"
  enabled        = true
}

resource "oci_core_default_route_table" "vpn_rt" {
  manage_default_resource_id = oci_core_vcn.vpn_vcn.default_route_table_id
  display_name               = "${var.instance_name}-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.vpn_igw.id
  }
}

resource "oci_core_default_security_list" "vpn_sl" {
  manage_default_resource_id = oci_core_vcn.vpn_vcn.default_security_list_id
  display_name               = "${var.instance_name}-sl"

  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
    stateless   = false
  }

  # Main stealth VPN port (looks like normal HTTPS traffic)
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    stateless   = false
    description = "VLESS + Reality (HTTPS camouflage)"
    tcp_options {
      min = var.vpn_port
      max = var.vpn_port
    }
  }

  # Temporary one-time QR code setup page (server process auto-shuts down after 30 minutes)
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    stateless   = false
    description = "Temporary QR setup page (auto-closes after 30 min)"
    tcp_options {
      min = var.setup_page_port
      max = var.setup_page_port
    }
  }

  # Optional SSH fallback for troubleshooting
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    stateless   = false
    description = "SSH access"
    tcp_options {
      min = 22
      max = 22
    }
  }
}

resource "oci_core_subnet" "vpn_subnet" {
  compartment_id      = var.compartment_ocid
  vcn_id              = oci_core_vcn.vpn_vcn.id
  display_name        = "${var.instance_name}-subnet"
  cidr_block          = "10.0.1.0/24"
  dns_label           = "vpnsubnet"
  route_table_id      = oci_core_vcn.vpn_vcn.default_route_table_id
  security_list_ids   = [oci_core_vcn.vpn_vcn.default_security_list_id]
  prohibit_public_ip_on_vnic = false
}
