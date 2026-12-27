variable "account_id" {
  description = "Cloudflare account id (not a secret)."
  type        = string
}

variable "name" {
  description = "Name of the Worker, the first part of its address: https://<name>.<account subdomain>.workers.dev"
  type        = string
}

variable "region" {
  description = "OCI region of the bucket."
  type        = string
}

variable "namespace" {
  description = "Object Storage namespace of the tenancy."
  type        = string
}

variable "bucket" {
  description = "Private bucket with the pictures."
  type        = string
}

variable "folder" {
  description = "The only folder the CDN can read, with a slash at the end. worker.js allows the same one."
  type        = string
  default     = "catalog/images/"
}

variable "bucket_link_expires" {
  description = "Last day of the read-only link to the folder (RFC 3339). Another date makes a new link and gives it to the Worker."
  type        = string
  default     = "2028-12-31T00:00:00Z"
}
