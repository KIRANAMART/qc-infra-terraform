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
  description = "Your public IP(s) as /32, allowed to SSH to the k3s node (kubectl goes through the SSH tunnel)."
  type        = list(string)
}

variable "ssh_public_key" {
  description = "Your SSH public key (one line). Logs in as ubuntu on the k3s node. Public, not a secret."
  type        = string
}

variable "k3s_version" {
  description = "k3s release for the dev node (stable channel)."
  type        = string
  default     = "v1.37.4+k3s1"
}

variable "k3s_ocpus" {
  description = "OCPUs of the k3s node (Always Free: 4 in total)."
  type        = number
  default     = 2
}

variable "k3s_memory_in_gbs" {
  description = "Memory of the k3s node in GB (Always Free: 24 in total)."
  type        = number
  default     = 12
}

variable "cloudflare_zone_id" {
  description = "Cloudflare zone id. Empty until the domain is bought; then DNS records are created."
  type        = string
  default     = ""
}

variable "cloudflare_account_id" {
  description = "Cloudflare account id. Empty = no image CDN (docs/image-cdn.md)."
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
