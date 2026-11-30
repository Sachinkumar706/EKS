# Nielsen EKS upgrade POC (slim Terraform + Helm)

Lab cluster that mirrors Nielsen’s provisioning pattern:

- Terraform / OpenTofu owns VPC, EKS control plane, node group, pinned EKS add-ons
- Helm owns the demo application (and optional legacy fixture for Pluto)
- File-only Pluto negatives live under `lab-negatives/` (not under `apps/`)

Does **not** clone full StackGen `installation/aws/cluster` (no Karpenter, Temporal, ACM/NLB).

## Baseline (fresh create)

| Component | Version |
|-----------|---------|
| EKS | **1.31** |
| Node group | same minor as `cluster_version` |
| vpc-cni | v1.23.3-eksbuild.1 |
| coredns | v1.11.4-eksbuild.104 |
| kube-proxy | v1.31.14-eksbuild.76 |
| aws-ebs-csi-driver | v1.68.0-eksbuild.1 |
| aws-efs-csi-driver | v3.6.0-eksbuild.1 |
| eks-pod-identity-agent | v1.5.0-eksbuild.3 |
| cert-manager | v1.19.6-eksbuild.13 |
| kube-state-metrics | v2.20.0-eksbuild.11 |
| metrics-server | v0.8.1-eksbuild.24 |
| prometheus-node-exporter | v1.12.1-eksbuild.12 |

Region default: `ap-south-1`. Cluster name: `nielsen-eks-upgrade-poc`.

**Before apply on a new machine:** set your public IP in `terraform/eks.tf` (`cluster_endpoint_public_access_cidrs`).

## Quick start

```bash
cd nielsen-eks-upgrade-poc
# export AWS credentials for the lab account

make init
make plan
# review plan, then:
make apply
make kubeconfig
make demo-app
```

## Helm / Pluto test helpers

```bash
make helm-diff          # expect exit 0 when in sync
make helm-diff-drift    # expect exit 2 (forced drift)
make pluto-135          # Pluto target Kubernetes 1.35
make pluto-file         # file-only deprecated APIs under lab-negatives/
make legacy-app         # install busybox chart (no deprecated APIs in-chart)
make legacy-app-delete
```

Aiden Pluto NO-GO (file scan): pass `pluto_paths: lab-negatives/pluto/deprecated-apis.yaml`
or set `project_dir` so the fixture is included intentionally.

## Upgrade hop (manual later)

1. Preflight: `make plan` (no drift), Pluto, helm-diff, add-on matrix
2. Bump one minor in `terraform/tfvars/poc.tfvars` (+ compatible add-on pins)
3. `make plan-out` then `make apply-plan`
4. Post-check nodes + `make helm-diff` + `make helm-dry-run`
