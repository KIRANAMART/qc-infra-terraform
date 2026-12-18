variable "tenancy_ocid" {
  description = "OCI tenancy OCID (availability domains are listed at tenancy level)."
  type        = string
}

variable "compartment_ocid" {
  description = "Compartment for the VM."
  type        = string
}

variable "subnet_id" {
  description = "Public subnet OCID (from modules/oci-network)."
  type        = string
}

variable "name" {
  description = "Display name of the VM."
  type        = string
}

variable "hostname" {
  description = "Hostname / DNS label inside the VCN (letters and digits, max 15)."
  type        = string
  default     = "k3s1"
}

variable "availability_domain_index" {
  description = "Which availability domain to use (Mumbai has one, index 0)."
  type        = number
  default     = 0
}

variable "ocpus" {
  description = "A1 OCPUs. Always Free allows 4 in total."
  type        = number
  default     = 2

  validation {
    condition     = var.ocpus >= 1 && var.ocpus <= 4
    error_message = "Always Free A1 allows 1 to 4 OCPUs."
  }
}

variable "memory_in_gbs" {
  description = "A1 memory in GB. Always Free allows 24 in total."
  type        = number
  default     = 12

  validation {
    condition     = var.memory_in_gbs >= 6 && var.memory_in_gbs <= 24
    error_message = "Use 6 to 24 GB (Always Free allows 24 GB in total)."
  }
}

variable "boot_volume_size_in_gbs" {
  description = "Boot volume size. Always Free block storage is 200 GB in total."
  type        = number
  default     = 100

  validation {
    condition     = var.boot_volume_size_in_gbs >= 50 && var.boot_volume_size_in_gbs <= 200
    error_message = "Use 50 to 200 GB (Always Free block storage is 200 GB in total)."
  }
}

variable "ssh_public_key" {
  description = "SSH public key (one line, ssh-ed25519 ...) allowed to log in as ubuntu."
  type        = string

  validation {
    condition     = can(regex("^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp256) ", var.ssh_public_key))
    error_message = "ssh_public_key must be an OpenSSH public key line (ssh-ed25519 AAAA...)."
  }
}

variable "k3s_version" {
  description = "k3s release installed on first boot (stable channel)."
  type        = string
}

variable "freeform_tags" {
  description = "Tags added to the VM."
  type        = map(string)
  default     = {}
}
