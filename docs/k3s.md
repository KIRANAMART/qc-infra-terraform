# k3s dev node (KAN-35)

One Always Free Ampere A1 VM (2 OCPU, 12 GB, Ubuntu 24.04 ARM) in the dev subnet. cloud-init installs k3s
(`modules/oci-k3s-node/cloud-init.yaml.tftpl`): Traefik ingress, ServiceLB, metrics-server, Kubernetes
Secrets encrypted at rest. Add-ons (cert-manager, Sealed Secrets, Argo CD) come from qc-gitops.

Open to the internet: 80/443 only. SSH: only `OCI_ADMIN_CIDRS`. Kubernetes API (6443): **not open**; kubectl uses an SSH tunnel.

## 1. SSH key (once, on your laptop)
```bash
ssh-keygen -t ed25519 -f ~/.ssh/kiranamart_dev -C kiranamart-dev
gh variable set SSH_PUBLIC_KEY -R KIRANAMART/qc-infra-terraform < ~/.ssh/kiranamart_dev.pub
```
The public key (`.pub`) is not secret. The private key never leaves your laptop.

## 2. Create the node
Merge the PR, approve "Apply (dev)". The run summary shows the node IP and the dev domain
(`<ip-dashed>.sslip.io`, a free wildcard DNS name that resolves to the IP, used until a real domain exists).
`Out of host capacity` = Oracle has no free A1 capacity right now: re-run the workflow later.

## 3. Check k3s (about 5 minutes after create)
```bash
IP=<node ip>
ssh -i ~/.ssh/kiranamart_dev ubuntu@$IP 'cloud-init status --wait && sudo k3s kubectl get nodes'
```

## 4. kubectl from your laptop through an SSH tunnel
```bash
mkdir -p ~/.kube
ssh -i ~/.ssh/kiranamart_dev ubuntu@$IP 'sudo cat /etc/rancher/k3s/k3s.yaml' \
  | sed 's#https://127.0.0.1:6443#https://127.0.0.1:16443#; s#: default$#: kiranamart-dev#' > ~/.kube/kiranamart-dev.yaml
chmod 600 ~/.kube/kiranamart-dev.yaml
ssh -i ~/.ssh/kiranamart_dev -fN -L 16443:127.0.0.1:6443 ubuntu@$IP   # tunnel in the background
export KUBECONFIG=~/.kube/kiranamart-dev.yaml
kubectl get nodes
```
The kubeconfig holds cluster-admin credentials: keep it only on your laptop (never in Git or chat).

## 5. Check the API is not public
```bash
nc -zv -w 5 $IP 6443   # must time out
```

## When your home IP changes
SSH stops working. Update the secret `OCI_ADMIN_CIDRS` (`["<new ip>/32"]`, `curl -4 ifconfig.me`) and run
`gh workflow run terraform-apply.yml -R KIRANAMART/qc-infra-terraform --ref main`.

## Rebuild the node
Image and cloud-init changes are ignored after create, so a normal apply never rebuilds the node.
To rebuild on purpose (everything on the node is lost): Oracle console > Compute > Instances > `kiranamart-dev-k3s1` >
Terminate, tick "Permanently delete the attached boot volume" (stays inside the free 200 GB), then re-run the apply workflow.
