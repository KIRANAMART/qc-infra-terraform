# terraform test, with made-up providers: nothing is created.
mock_provider "cloudflare" {}

mock_provider "oci" {
  mock_resource "oci_objectstorage_preauthrequest" {
    defaults = {
      access_uri = "/p/made-up/n/ns/b/kiranamart-dev-media/o/"
    }
  }
}

variables {
  account_id = "0123456789abcdef0123456789abcdef"
  name       = "kiranamart-dev-images"
  region     = "ap-mumbai-1"
  namespace  = "ns"
  bucket     = "kiranamart-dev-media"
}

run "the_worker_reads_one_folder_through_the_cache" {
  assert {
    condition = (
      oci_objectstorage_preauthrequest.images.access_type == "AnyObjectRead" &&
      oci_objectstorage_preauthrequest.images.object_name == "catalog/images/" &&
      oci_objectstorage_preauthrequest.images.bucket_listing_action == "Deny"
    )
    error_message = "The link must only read catalog/images/, without a list."
  }

  assert {
    condition     = cloudflare_workers_script.images.bindings[0].text == "https://objectstorage.ap-mumbai-1.oraclecloud.com/p/made-up/n/ns/b/kiranamart-dev-media/o/"
    error_message = "BUCKET_URL must be the full link, ending with /o/."
  }

  assert {
    condition     = cloudflare_workers_script.images.bindings[0].type == "secret_text" && cloudflare_workers_script.images.cache_options.enabled
    error_message = "The link must be a secret and the cache must be on."
  }

  assert {
    condition     = cloudflare_workers_script_subdomain.images.enabled && !cloudflare_workers_script_subdomain.images.previews_enabled
    error_message = "One public address only."
  }
}
