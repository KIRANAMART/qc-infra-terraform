terraform {
  required_version = ">= 1.12.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.30"
    }
    oci = {
      source  = "oracle/oci"
      version = "~> 9.16"
    }
  }
}
