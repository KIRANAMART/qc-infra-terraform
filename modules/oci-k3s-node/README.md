# oci-k3s-node

One Always Free Ampere A1 VM (Ubuntu 24.04 ARM) that installs k3s on first boot through cloud-init (`cloud-init.yaml.tftpl`):
Traefik ingress, ServiceLB, metrics-server, secrets encrypted at rest. Oracle's default iptables REJECT rules are removed; the VCN security list is the firewall.

- Image and cloud-init changes are ignored after creation (no surprise rebuild). Rebuild on purpose with `terraform apply -replace=module.k3s.oci_core_instance.this`.
- Always Free A1 limit: 4 OCPU + 24 GB RAM, 200 GB block storage in total.
- "Out of host capacity" on create is an Oracle capacity issue in the region: re-run the apply later.
- Kubernetes API: SSH tunnel to `127.0.0.1:6443` (see `docs/k3s.md`).
