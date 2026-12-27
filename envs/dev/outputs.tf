output "vcn_id" {
  description = "OCID of the dev VCN."
  value       = module.network.vcn_id
}

output "public_subnet_id" {
  description = "OCID of the dev public subnet."
  value       = module.network.public_subnet_id
}

output "k3s_public_ip" {
  description = "Public IP of the k3s node."
  value       = module.k3s.public_ip
}

output "dev_domain" {
  description = "Free wildcard domain for dev until a real domain exists (sslip.io resolves to the node IP)."
  value       = "${replace(module.k3s.public_ip, ".", "-")}.sslip.io"
}

output "dns_hostnames" {
  description = "Cloudflare hostnames (empty until the domain exists)."
  value       = try(module.dns[0].hostnames, {})
}

output "object_storage_namespace" {
  description = "Object Storage namespace (S3 endpoint: https://<namespace>.compat.objectstorage.<region>.oraclecloud.com)."
  value       = module.storage.namespace
}

output "bucket_names" {
  description = "Private dev buckets (backups, media)."
  value       = module.storage.bucket_names
}

output "image_cdn_worker" {
  description = "Image CDN: https://<this>.<account subdomain>.workers.dev (empty until the account id is set)."
  value       = try(module.image_cdn[0].worker_name, "")
}
