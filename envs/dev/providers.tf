# Credentials come from TF_VAR_* environment variables (CI secrets or your shell),
# never from files in this repo.
provider "oci" {
  tenancy_ocid = var.tenancy_ocid
  user_ocid    = var.user_ocid
  fingerprint  = var.fingerprint
  private_key  = var.private_key
  region       = var.region
}

# Reads CLOUDFLARE_API_TOKEN from the environment.
provider "cloudflare" {}
