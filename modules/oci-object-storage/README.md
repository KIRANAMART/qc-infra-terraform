# oci-object-storage

Private Object Storage buckets (KAN-36). Default: `<name>-backups` (PostgreSQL dumps) and `<name>-media` (images).

- `access_type = NoPublicAccess`: anonymous requests get 404, only signed S3/OCI requests work.
- Versioning off and Oracle-managed encryption (reasons in the checkov skips): Always Free has 20 GB in total.
- Apps in k3s reach the buckets through the S3-compatible endpoint `https://<namespace>.compat.objectstorage.<region>.oraclecloud.com`
  with a Customer Secret Key of a storage-only user. See `docs/object-storage.md`.
