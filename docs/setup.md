# Setup: Oracle Cloud, Cloudflare and GitHub (KAN-32)

One-time steps a person does by hand. After them, every change goes through a PR:
checks + plan comment on the PR, apply after merge with approval.

## 1. Oracle Cloud (Always Free)
1. Sign up at https://signup.cloud.oracle.com. **Home region: India West (Mumbai) `ap-mumbai-1`** (cannot change later; Always Free resources exist only there).
2. Billing > Budgets: create a budget of 1 USD with an alert to your email (safety net; Always Free should cost 0).
3. Identity > Compartments: create `kiranamart-dev`. Copy its OCID.
4. Object Storage > Buckets (in `kiranamart-dev`): create `kiranamart-tfstate`, Standard tier, private, **Object Versioning: enabled**. Copy the **namespace** shown on the bucket page.
5. Identity > Domains > Default:
   - Group `terraform-ci`, user `terraform-ci` (no console password) in that group.
   - Policy in the root compartment, name `terraform-ci`:
     ```
     Allow group 'Default'/'terraform-ci' to manage all-resources in compartment kiranamart-dev
     ```
   - User `terraform-ci` > API keys > Add API key > Generate key pair. Download the private key, copy the **fingerprint**, the **user OCID** and the **tenancy OCID** from the config preview.
   - Rotate this key every 90 days (add new key, update the GitHub secret, delete old key).

## 2. Cloudflare (free)
1. Create an account. When the domain is bought (brand not final yet): Add site > Free plan > change the registrar nameservers to Cloudflare's. Copy the **Zone ID**.
2. My Profile > API Tokens > Create token > template "Edit zone DNS", zone = that domain. Copy the token.
   Until the domain exists, create a token with "Zone: Read" on all zones so the provider can start.
3. For the pictures of the shop (KAN-429) the token also needs "Account > Workers Scripts > Edit": `docs/image-cdn.md`.

## 3. GitHub (repo qc-infra-terraform > Settings)
**Secrets** (Secrets and variables > Actions > Secrets):

| Name | Value |
|---|---|
| `OCI_TENANCY_OCID` | tenancy OCID |
| `OCI_USER_OCID` | `terraform-ci` user OCID |
| `OCI_FINGERPRINT` | API key fingerprint |
| `OCI_PRIVATE_KEY` | full PEM file content |
| `OCI_COMPARTMENT_OCID` | `kiranamart-dev` OCID |
| `OCI_ADMIN_CIDRS` | your IP as JSON list, e.g. `["203.0.113.10/32"]` (`curl -4 ifconfig.me`) |
| `CLOUDFLARE_API_TOKEN` | Cloudflare token |

**Variables** (same page > Variables):

| Name | Value |
|---|---|
| `TF_STATE_BUCKET` | `kiranamart-tfstate` |
| `TF_STATE_NAMESPACE` | Object Storage namespace |
| `OCI_REGION` | `ap-mumbai-1` |
| `CLOUDFLARE_ZONE_ID` | zone id (leave unset until the domain exists) |
| `CLOUDFLARE_ACCOUNT_ID` | Cloudflare account id; switches the image CDN on (KAN-429, `docs/image-cdn.md`); not a secret |
| `DNS_RECORDS_DEV` | optional JSON map, e.g. `{"admin":{"name":"admin.dev","type":"A","content":"<node IP>"}}` |
| `SSH_PUBLIC_KEY` | your SSH public key line for the k3s node (KAN-35, `docs/k3s.md`); public, not a secret |
| `TF_PLAN_ENABLED` | `true` (turns on "Plan (dev)" and the apply workflow) |

**Environment** (Settings > Environments > New environment `dev`): Required reviewers = you; Deployment branches = `main` only. This is the apply approval.

**Ruleset** (Settings > Rules > the main ruleset > Require status checks): add `Terraform (fmt, validate, tflint)`, `Checkov`, `Plan (dev)`. A skipped "Plan (dev)" (before `TF_PLAN_ENABLED`) counts as passed.

## 4. Local tools (Ubuntu)
```bash
# Terraform 1.17.3 (HashiCorp apt repo)
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform=1.17.3-1
# tflint 0.66.0
curl -sL https://github.com/terraform-linters/tflint/releases/download/v0.66.0/tflint_linux_amd64.zip -o /tmp/tflint.zip && sudo unzip -o /tmp/tflint.zip -d /usr/local/bin
# checkov + pre-commit
pipx install checkov==3.4.15 && pipx install pre-commit && pre-commit install
```

## How a change flows
```
branch KAN-xx -> PR -> Terraform (fmt, validate, tflint) + Checkov + governance
                    -> Plan (dev): comment "Terraform plan: envs/dev" on the PR
merge to main    -> terraform-apply: Plan (dev) in the run summary
                    -> Apply (dev) waits for your approval -> apply
rollback         -> git revert the PR, same flow
```
