# KAN-36: private Object Storage buckets for dev (Always Free: 20 GB total, 50k requests/month).
#   <name>-backups -> nightly PostgreSQL dumps from k3s (retention done by the backup job, 14 days)
#   <name>-media   -> product/category images; never public, served through the CDN/backend later
# Apps reach them through the S3-compatible API with a Customer Secret Key of a storage-only user
# (created by hand in the console, see docs/object-storage.md). Keys never go in Terraform state.
data "oci_objectstorage_namespace" "this" {
  compartment_id = var.compartment_ocid
}

resource "oci_objectstorage_bucket" "this" {
  for_each = toset(var.buckets)

  #checkov:skip=CKV_OCI_8:Versioning off on purpose: Always Free has 20 GB in total; backups are dated files with 14-day retention
  #checkov:skip=CKV_OCI_9:Encrypted at rest with Oracle-managed keys; a customer KMS key (Vault) is not needed for Phase 1 dev data
  compartment_id        = var.compartment_ocid
  namespace             = data.oci_objectstorage_namespace.this.namespace
  name                  = "${var.name}-${each.key}"
  access_type           = "NoPublicAccess"
  storage_tier          = "Standard"
  object_events_enabled = true
  versioning            = "Disabled"
  freeform_tags         = var.freeform_tags
}
