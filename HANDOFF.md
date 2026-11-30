# Teammate handoff — fresh 1.31 lab

## What this zip is

Clean lab sources for `nielsen-eks-upgrade-poc` at **EKS 1.31**, with:

- VPC + EKS + managed node group `ng-1`
- 10 pinned EKS add-ons (see `terraform/tfvars/poc.tfvars`)
- Helm charts: `apps/demo-app`, `apps/legacy-app`
- Pluto file fixture: `lab-negatives/pluto/deprecated-apis.yaml`

No Terraform state, no `.terraform/`, no session evidence, no AWS key dumps.

## Prerequisites

- AWS account access (same lab account / region you agree on)
- Tools: `terraform` or `tofu` (>= 1.5), `aws` CLI, `kubectl`, `helm`, `helm-diff` plugin, `pluto`
- Region: `ap-south-1` (change in tfvars if needed)

## Must-edit before first apply

1. **Public API CIDR** in `terraform/eks.tf`:
   `cluster_endpoint_public_access_cidrs` — replace with *your* public IP `/32`.
2. Confirm `cluster_name` / `region` in `terraform/tfvars/poc.tfvars` will not collide with an existing cluster.

## Create cluster

```bash
cd nielsen-eks-upgrade-poc
eval "$(aws configure export-credentials --format env)"   # or your SSO flow
make init
make plan
make apply
make kubeconfig
make verify-addons
make demo-app
```

Expect: control plane **1.31**, workers on **1.31.x**, all 10 add-ons ACTIVE.

## Deprecated APIs (Pluto)

- File fixture only: `lab-negatives/pluto/deprecated-apis.yaml`
- `make pluto-file` (targets k8s 1.35)
- For Aiden NO-GO: `pluto_paths: lab-negatives/pluto/deprecated-apis.yaml`
- Do **not** `kubectl apply` that fixture on modern clusters (APIs removed)

`make legacy-app` installs a busybox chart; it is **not** the Pluto negative.

## Suggested Aiden dry-run after create

Short prompt with `project_dir` pointing at this repo, `dry_run: yes`, target one hop (e.g. 1.31 → 1.32).

## Do not commit / share

Anything like `rootaccount.txt`, `key-*.json`, `*-events.tsv`, `terraform.tfstate`, `sessions/`.
