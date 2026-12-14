output "hostnames" {
  description = "Full hostname of every record, by key."
  value       = { for k, r in cloudflare_dns_record.this : k => r.name }
}
