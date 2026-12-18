# One VCN with one public subnet: enough for a single Always Free k3s node (Ampere A1)
# behind Cloudflare. HTTP/HTTPS are open to the internet (Cloudflare proxies them);
# admin_ports (default only SSH) are open only to admin_cidrs. The Kubernetes API (6443)
# is not opened: kubectl goes through an SSH tunnel (KAN-35).

locals {
  dns_label = substr(replace(lower(var.name), "/[^a-z0-9]/", ""), 0, 15)
}

resource "oci_core_vcn" "this" {
  compartment_id = var.compartment_ocid
  cidr_blocks    = [var.vcn_cidr]
  display_name   = "${var.name}-vcn"
  dns_label      = local.dns_label
  freeform_tags  = var.freeform_tags
}

resource "oci_core_internet_gateway" "this" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-igw"
  enabled        = true
  freeform_tags  = var.freeform_tags
}

resource "oci_core_route_table" "public" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-public-rt"
  freeform_tags  = var.freeform_tags

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.this.id
  }
}

resource "oci_core_security_list" "public" {
  #checkov:skip=CKV_OCI_17:Stateful rules on purpose. Stateless ingress would need a matching egress rule for every reply port (k3s, ACME, apt); the open ports are still limited to 80/443 and admin_cidrs.
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-public-sl"
  freeform_tags  = var.freeform_tags

  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
    stateless   = false
  }

  dynamic "ingress_security_rules" {
    for_each = toset([80, 443])
    content {
      source    = "0.0.0.0/0"
      protocol  = "6" # TCP
      stateless = false
      tcp_options {
        min = ingress_security_rules.value
        max = ingress_security_rules.value
      }
    }
  }

  dynamic "ingress_security_rules" {
    for_each = { for pair in setproduct(var.admin_cidrs, var.admin_ports) : "${pair[0]}-${pair[1]}" => pair }
    content {
      source    = ingress_security_rules.value[0]
      protocol  = "6"
      stateless = false
      tcp_options {
        min = ingress_security_rules.value[1]
        max = ingress_security_rules.value[1]
      }
    }
  }

  # Traffic inside the VCN (node to node, pods).
  ingress_security_rules {
    source    = var.vcn_cidr
    protocol  = "all"
    stateless = false
  }
}

resource "oci_core_subnet" "public" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.this.id
  cidr_block                 = var.public_subnet_cidr
  display_name               = "${var.name}-public"
  dns_label                  = "public"
  route_table_id             = oci_core_route_table.public.id
  security_list_ids          = [oci_core_security_list.public.id]
  prohibit_public_ip_on_vnic = false
  freeform_tags              = var.freeform_tags
}
