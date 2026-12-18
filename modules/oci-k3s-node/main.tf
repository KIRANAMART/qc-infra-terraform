# One Always Free Ampere A1 VM (Ubuntu 24.04 ARM) that installs k3s on first boot (cloud-init).
# Always Free limit for A1 in the home region: 4 OCPU + 24 GB RAM in total, 200 GB block storage.
# The Kubernetes API listens on the node; reach it through an SSH tunnel (docs/k3s.md), never publicly.

data "oci_identity_availability_domains" "this" {
  compartment_id = var.tenancy_ocid
}

# Newest Canonical Ubuntu 24.04 image for the A1 shape (aarch64, not "Minimal").
data "oci_core_images" "ubuntu" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = "VM.Standard.A1.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"

  filter {
    name   = "display_name"
    values = ["^Canonical-Ubuntu-24\\.04-aarch64-.*"]
    regex  = true
  }
}

locals {
  availability_domain = data.oci_identity_availability_domains.this.availability_domains[var.availability_domain_index].name
}

resource "oci_core_instance" "this" {
  compartment_id      = var.compartment_ocid
  availability_domain = local.availability_domain
  display_name        = var.name
  shape               = "VM.Standard.A1.Flex"
  freeform_tags       = var.freeform_tags

  # In-transit encryption between the VM and its boot volume.
  # The API requires network_type whenever launch_options is set; A1 is paravirtualized only.
  launch_options {
    network_type                        = "PARAVIRTUALIZED"
    boot_volume_type                    = "PARAVIRTUALIZED"
    remote_data_volume_type             = "PARAVIRTUALIZED"
    is_pv_encryption_in_transit_enabled = true
  }

  shape_config {
    ocpus         = var.ocpus
    memory_in_gbs = var.memory_in_gbs
  }

  source_details {
    source_type             = "image"
    source_id               = data.oci_core_images.ubuntu.images[0].id
    boot_volume_size_in_gbs = var.boot_volume_size_in_gbs
  }

  create_vnic_details {
    subnet_id        = var.subnet_id
    assign_public_ip = true
    hostname_label   = var.hostname
  }

  # Only IMDS v2 (token based) metadata endpoint.
  instance_options {
    are_legacy_imds_endpoints_disabled = true
  }

  agent_config {
    is_monitoring_disabled = false
    is_management_disabled = false
  }

  metadata = {
    ssh_authorized_keys = var.ssh_public_key
    user_data = base64encode(templatefile("${path.module}/cloud-init.yaml.tftpl", {
      k3s_version = var.k3s_version
    }))
  }

  lifecycle {
    # A newer Ubuntu image or an edited cloud-init must not rebuild the running server.
    # To rebuild on purpose: terraform apply -replace=module.k3s.oci_core_instance.this
    ignore_changes = [source_details[0].source_id, metadata["user_data"]]
  }
}
