output "worker_name" {
  description = "Name of the Worker. Its address is https://<worker_name>.<account subdomain>.workers.dev"
  value       = cloudflare_workers_script.images.script_name

  # Known only when the address is switched on.
  depends_on = [cloudflare_workers_script_subdomain.images]
}
