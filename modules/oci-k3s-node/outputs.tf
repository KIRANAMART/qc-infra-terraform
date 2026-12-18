output "instance_id" {
  description = "OCID of the k3s VM."
  value       = oci_core_instance.this.id
}

output "public_ip" {
  description = "Public IP of the k3s VM (SSH, HTTP/HTTPS ingress)."
  value       = oci_core_instance.this.public_ip
}

output "private_ip" {
  description = "Private IP of the k3s VM inside the VCN."
  value       = oci_core_instance.this.private_ip
}
