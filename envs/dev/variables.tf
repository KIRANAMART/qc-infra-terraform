variable "tenancy_ocid" {
  description = "OCI tenancy OCID."
  type        = string
}

variable "user_ocid" {
  description = "OCID of the OCI user that runs Terraform (terraform-ci)."
  type        = string
}

variable "fingerprint" {
  description = "Fingerprint of that user's API key."
  type        = string
}

variable "private_key" {
  description = "PEM private key of that user's API key."
  type        = string
  sensitive   = true
}

variable "region" {
  description = "OCI home region. Always Free resources exist only in the home region."
  type        = string
  default     = "ap-mumbai-1"
}

variable "compartment_ocid" {
  description = "OCID of the kiranamart-dev compartment."
  type        = string
}

variable "admin_cidrs" {
  description = "Your public IP(s) as /32, allowed to SSH and reach the Kubernetes API."
  type        = list(string)
}

variable "cloudflare_zone_id" {
  description = "Cloudflare zone id. Empty until the domain is bought; then DNS records are created."
  type        = string
  default     = ""
}

variable "dns_records" {
  description = "DNS records for dev (see modules/cloudflare-dns)."
  type = map(object({
    name    = string
    type    = string
    content = string
    proxied = optional(bool, true)
    ttl     = optional(number, 1)
    comment = optional(string, "managed by qc-infra-terraform")
  }))
  default = {}
}
