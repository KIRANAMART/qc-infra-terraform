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

# KAN-35: the k3s dev node (Always Free Ampere A1).
module "k3s" {
  source = "../../modules/oci-k3s-node"

  tenancy_ocid     = var.tenancy_ocid
  compartment_ocid = var.compartment_ocid
  subnet_id        = module.network.public_subnet_id
  name             = "${local.name}-k3s1"
  ocpus            = var.k3s_ocpus
  memory_in_gbs    = var.k3s_memory_in_gbs
  ssh_public_key   = var.ssh_public_key
  k3s_version      = var.k3s_version
  freeform_tags    = local.tags
}

module "dns" {
  source = "../../modules/cloudflare-dns"
  count  = var.cloudflare_zone_id == "" ? 0 : 1

  zone_id = var.cloudflare_zone_id
  records = var.dns_records
}

# KAN-36: private buckets for PostgreSQL backups and media (S3-compatible API).
module "storage" {
  source = "../../modules/oci-object-storage"

  compartment_ocid = var.compartment_ocid
  name             = local.name
  freeform_tags    = local.tags
}

# KAN-429: Cloudflare in front of the product pictures. Needs no domain; off until the account id is set.
module "image_cdn" {
  source = "../../modules/image-cdn"
  count  = var.cloudflare_account_id == "" ? 0 : 1

  account_id = var.cloudflare_account_id
  name       = "${local.name}-images"
  region     = var.region
  namespace  = module.storage.namespace
  bucket     = module.storage.bucket_names["media"]
}
