locals {
  name = "kiranamart-dev"
  tags = {
    project     = "kiranamart"
    environment = "dev"
    managed_by  = "terraform"
  }
}

module "network" {
  source = "../../modules/oci-network"

  compartment_ocid = var.compartment_ocid
  name             = local.name
  admin_cidrs      = var.admin_cidrs
  freeform_tags    = local.tags
}

module "dns" {
  source = "../../modules/cloudflare-dns"
  count  = var.cloudflare_zone_id == "" ? 0 : 1

  zone_id = var.cloudflare_zone_id
  records = var.dns_records
}
