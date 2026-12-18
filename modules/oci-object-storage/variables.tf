variable "compartment_ocid" {
  description = "OCID of the compartment that holds the buckets."
  type        = string
}

variable "name" {
  description = "Name prefix, for example kiranamart-dev. Bucket names become <name>-<bucket>."
  type        = string
}

variable "buckets" {
  description = "Bucket suffixes to create. All buckets are private (NoPublicAccess)."
  type        = list(string)
  default     = ["backups", "media"]
}

variable "freeform_tags" {
  description = "Tags added to every bucket."
  type        = map(string)
  default     = {}
}
