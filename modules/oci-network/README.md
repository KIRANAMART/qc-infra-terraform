# oci-network

VCN + public subnet + internet gateway + security list for the Always Free k3s node.
Open to the internet: TCP 80/443 only. `admin_ports` (default SSH 22 only): only from `admin_cidrs`. The Kubernetes API (6443) is not opened; use an SSH tunnel.
All resources are free (OCI networking has no charge).
