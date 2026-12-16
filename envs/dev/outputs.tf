output "vcn_id" {
  description = "OCID of the dev VCN."
  value       = module.network.vcn_id
}

output "public_subnet_id" {
  description = "OCID of the dev public subnet."
  value       = module.network.public_subnet_id
}

output "dns_hostnames" {
  description = "Cloudflare hostnames (empty until the domain exists)."
  value       = try(module.dns[0].hostnames, {})
}
