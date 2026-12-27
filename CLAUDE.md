# qc-infra-terraform

Infrastructure as code for KiranaMart (Terraform). Build Phase 1 runs on **Oracle Cloud Always Free** (home region Mumbai `ap-mumbai-1`) + **Cloudflare free** (DNS, TLS, CDN). AWS (Mumbai `ap-south-1`, DR Hyderabad `ap-south-2`) comes for production in Build Phase 3.

## Status
KAN-32 (AWS-2) added the structure, remote state and CI:
- `modules/oci-network` (VCN, public subnet, 80/443 open, SSH 22 only from `admin_cidrs`, 6443 closed), `modules/cloudflare-dns` (records in one zone).
- KAN-35: `modules/oci-k3s-node` (Always Free A1 VM, Ubuntu 24.04 ARM, k3s by cloud-init; image/cloud-init changes ignored after create). kubectl only through an SSH tunnel; free dev domain `<ip-dashed>.sslip.io` (output `dev_domain`). Steps: `docs/k3s.md`.
- KAN-36: `modules/oci-object-storage` (private buckets `kiranamart-dev-backups` + `kiranamart-dev-media`, S3-compatible). Storage user + Customer Secret Key are made by hand: `docs/object-storage.md`.
- KAN-429: `modules/image-cdn` (Cloudflare Worker with cache in front of one folder of the media bucket, on `workers.dev`, off until the repo variable `CLOUDFLARE_ACCOUNT_ID` is set): `docs/image-cdn.md`.
- `envs/dev`: root module. State in OCI Object Storage via the native `oci` backend (Terraform >= 1.12, lock file in the bucket); backend values from `-backend-config=backend.hcl` (git-ignored, see `backend.hcl.example`).
- CI: PR checks "Terraform (fmt, validate, tflint)", "Checkov" (any finding fails), "Plan (dev)" (sticky PR comment with resource actions only; runs once repo variable `TF_PLAN_ENABLED=true`). `terraform-apply.yml` on merge: plan, then "Apply (dev)" waits for approval on GitHub environment `dev`.
- Secrets/variables list and account setup: `docs/setup.md`.

## Commands (Terraform 1.17.3, tflint 0.66.0, checkov 3.4.15)
| Task | Command |
|---|---|
| Format | `terraform fmt -recursive` |
| Validate (no cloud) | `terraform -chdir=envs/dev init -backend=false && terraform -chdir=envs/dev validate` |
| Lint | `tflint --init && tflint --recursive --config "$PWD/.tflint.hcl"` |
| Policy scan | `checkov --config-file .checkov.yaml` |
| Image CDN tests | `node --test modules/image-cdn/worker/worker.test.mjs` and `terraform -chdir=modules/image-cdn init -backend=false && terraform -chdir=modules/image-cdn test` |
| All hooks | `pre-commit run -a` (`.pre-commit-config.yaml`) |
| Plan (local, read-only) | `cd envs/dev && terraform init -backend-config=backend.hcl && terraform plan` |
| **Tests** | fmt + validate + tflint + checkov; plan in CI; no apply from laptops |

## Rules
- Never run `terraform apply` from a laptop. Apply happens from CI after the PR is approved.
- GitHub to AWS uses OIDC roles only. OCI (Phase 1) uses one API key of the `terraform-ci` user, kept only in GitHub secrets and rotated every 90 days.
- Plan output in PR comments shows only resource addresses (public repo); never print attribute values.
- Checkov findings are fixed, or skipped with `#checkov:skip=CKV_X:reason` on the resource (reason reviewed in the PR).
- No secrets in `.tf` or `.tfvars`; use AWS Secrets Manager references.
- Size small for Release 1 (~1,000 orders/day); keep the design ready to scale.
- Phase 1: Always Free only (A1 Flex k3s node, Object Storage, free networking); nothing that bills. Later on AWS, managed services first: EKS, RDS/Aurora PostgreSQL, ElastiCache Redis, S3 + CloudFront.

## How we work (all KiranaMart repos)
- Every change starts from a Jira ticket in project **KAN** (kiranamartshop.atlassian.net).
- Branch: `KAN-123-short-name` from `main`. Commits and PR title start with `KAN-123: `.
- Never push to `main`. Open a PR and fill the template: paste the Jira acceptance criteria the bot posts, tick only what is really done, tick the Definition of Done.
- PR checks that must be green: Jira key in branch/title, Jira acceptance criteria ticked, Definition of Done ticked, secret scan (gitleaks), plus this repo's own quality job.
- Rules: [CONTRIBUTING.md](CONTRIBUTING.md) and the [working agreement](https://github.com/KIRANAMART/qc-ci-templates/blob/main/WORKING_AGREEMENT.md).

## Design docs (source of truth for requirements)
| Doc | Link |
|---|---|
| 01 BRD | https://claude.ai/artifact/JTCgwKczSLmZze9zcMJ43w |
| 02 Questionnaire and decision register | https://claude.ai/artifact/R8cbQzzZYrVgCoAWe9CrpC |
| 03 SRS | https://claude.ai/artifact/6rgPpw854w5VnDjYR7HTc4 |
| 04 Solution architecture HLD/LLD | https://claude.ai/artifact/1MQMzWm4Z4xTzq8EPTjha4 |
| 05 App architecture web and mobile | https://claude.ai/artifact/HMGKFegPAH3rUNrb1WpBnM |
| 06 DB design and ERD | https://claude.ai/artifact/79VxMBMY1ZtptHvjjP1XgG |
| 07 API and integration contracts | https://claude.ai/artifact/SrZXjdhHknnDG26tfYYETu |
| 08 Business workflows and state machines | https://claude.ai/artifact/NW66Hq5jYQi6ZNrWCbZSsp |
| 09 Security and privacy | https://claude.ai/artifact/9VoP5hiviHzfj2SzLc8iim |
| 10 DevOps and deployment | https://claude.ai/artifact/Hf4o6Vg9S92mU7pN2972Nd |
| 11 Roadmap and milestones | https://claude.ai/artifact/PvrnXChC1ZoqnMXayCXooi |
| 12 Claude Code skills and plugins | https://claude.ai/artifact/Jgd5AU6LWepc7fUMK91z93 |
| 13 Admin web modules and theme | https://claude.ai/artifact/7Y8944sJj8UgRVEte1MGqF |
| 14 Sprint 0 kickoff plan | https://claude.ai/artifact/Bq1ZFCtqpp8H64za8uCxFi |

## Never do
- **This repo is public.** Never commit secrets, API keys, tokens, passwords, `.env` files or customer data. Secrets live in AWS Secrets Manager; local values go in `.env` (git-ignored).
- Never push to `main`, force-push shared branches, or merge without green checks and a review.
- Never edit generated code by hand (generated API clients, lockfiles except through the package manager).
- Never disable, skip or delete a test or check to make CI pass. Fix the cause.
- Never add a dependency without saying why in the PR.
