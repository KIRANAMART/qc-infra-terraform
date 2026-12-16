# oci-network

VCN + public subnet + internet gateway + security list for the Always Free k3s node.
Open to the internet: TCP 80/443 only. SSH (22) and Kubernetes API (6443): only `admin_cidrs`.
All resources are free (OCI networking has no charge).
