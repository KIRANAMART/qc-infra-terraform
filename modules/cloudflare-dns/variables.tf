variable "zone_id" {
  description = "Cloudflare zone id of the domain."
  type        = string
}

variable "records" {
  description = "DNS records by key. name is relative to the zone (for example admin.dev). proxied = orange cloud (Cloudflare CDN, WAF, free TLS)."
  type = map(object({
    name    = string
    type    = string
    content = string
    proxied = optional(bool, true)
    ttl     = optional(number, 1) # 1 = automatic
    comment = optional(string, "managed by qc-infra-terraform")
  }))
  default = {}
}
