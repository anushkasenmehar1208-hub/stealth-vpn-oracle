data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

# Automatically pick the latest Canonical Ubuntu 22.04 Minimal/Standard image for the selected shape
data "oci_core_images" "ubuntu" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "22.04"
  shape                    = var.instance_shape
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

# Generate a random secret path for the temporary QR code setup page
resource "random_password" "setup_token" {
  length  = 24
  special = false
}

# Generate a fresh SSH key pair so users never have to create or upload one manually
resource "tls_private_key" "ssh_key" {
  algorithm = "ED25519"
}

resource "oci_core_instance" "vpn_server" {
  compartment_id      = var.compartment_ocid
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  display_name        = var.instance_name
  shape               = var.instance_shape

  create_vnic_details {
    subnet_id        = oci_core_subnet.vpn_subnet.id
    assign_public_ip = true
    display_name     = "${var.instance_name}-vnic"
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu.images[0].id
  }

  metadata = {
    ssh_authorized_keys = tls_private_key.ssh_key.public_key_openssh
    user_data = base64encode(templatefile("${path.module}/scripts/cloud-init.sh.tftpl", {
      sni_domain      = var.sni_domain
      vpn_port        = var.vpn_port
      setup_page_port = var.setup_page_port
      setup_token     = random_password.setup_token.result
      profile_name    = var.instance_name
    }))
  }
}
