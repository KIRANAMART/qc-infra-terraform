# KAN-429: product pictures through Cloudflare without an own domain.
#
#   browser -> Cloudflare cache -> Worker (only on a cache miss) -> private OCI bucket, one folder
#
# workers.dev is free and needs no domain. Docs: docs/image-cdn.md

# The key of the Worker to the bucket: read one folder, no list, no write. The bucket itself stays private.
resource "oci_objectstorage_preauthrequest" "images" {
  namespace             = var.namespace
  bucket                = var.bucket
  name                  = var.name
  access_type           = "AnyObjectRead"
  object_name           = var.folder
  bucket_listing_action = "Deny"
  time_expires          = var.bucket_link_expires

  # The new link must be in the Worker before the old one stops.
  lifecycle {
    create_before_destroy = true
  }
}

resource "cloudflare_workers_script" "images" {
  account_id         = var.account_id
  script_name        = var.name
  main_module        = "worker.js"
  content_file       = "${path.module}/worker/worker.js"
  content_sha256     = filesha256("${path.module}/worker/worker.js")
  compatibility_date = "2026-12-01"

  # Workers Cache: Cloudflare answers from its cache and the Worker does not run. Every new version of the Worker
  # starts with an empty cache, which is also the way to take a picture down at once.
  cache_options = {
    enabled = true
  }

  bindings = [{
    name = "BUCKET_URL"
    type = "secret_text"
    text = sensitive("https://objectstorage.${var.region}.oraclecloud.com${oci_objectstorage_preauthrequest.images.access_uri}")
  }]
}

resource "cloudflare_workers_script_subdomain" "images" {
  account_id       = var.account_id
  script_name      = cloudflare_workers_script.images.script_name
  enabled          = true
  previews_enabled = false
}
