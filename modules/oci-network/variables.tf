variable "compartment_ocid" {
  description = "OCID of the compartment that holds the network."
  type        = string
}

variable "name" {
  description = "Name prefix, for example kiranamart-dev."
  type        = string
}

variable "vcn_cidr" {
  description = "CIDR block of the VCN."
  type        = string
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block of the public subnet (k3s node, load balancer)."
  type        = string
  default     = "10.10.1.0/24"
}

variable "admin_cidrs" {
  description = "CIDRs allowed to reach admin_ports (SSH). Never 0.0.0.0/0."
  type        = list(string)

  validation {
    condition     = length(var.admin_cidrs) > 0 && !contains(var.admin_cidrs, "0.0.0.0/0")
    error_message = "admin_cidrs must list at least one CIDR and must not contain 0.0.0.0/0."
  }
}

variable "admin_ports" {
  description = "TCP ports open only to admin_cidrs. Default SSH only; the Kubernetes API is reached through an SSH tunnel."
  type        = list(number)
  default     = [22]
}

variable "freeform_tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}
