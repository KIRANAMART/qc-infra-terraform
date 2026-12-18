output "namespace" {
  description = "Object Storage namespace of the tenancy (part of the S3 endpoint)."
  value       = data.oci_objectstorage_namespace.this.namespace
}

output "bucket_names" {
  description = "Bucket names by suffix."
  value       = { for k, b in oci_objectstorage_bucket.this : k => b.name }
}
