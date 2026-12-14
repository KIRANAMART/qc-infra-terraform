terraform {
  # 1.12+ has the native "oci" backend with state locking.
  required_version = ">= 1.12.0"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 9.16"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.30"
    }
  }

  # State lives in an OCI Object Storage bucket (Always Free: 20 GB) with a lock file.
  # Bucket, namespace, region and credentials come from -backend-config (backend.hcl,
  # never committed) so nothing account-specific is in this public repo.
  backend "oci" {
    key = "envs/dev/terraform.tfstate"
  }
}
