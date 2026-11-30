# Pin every managed add-on to the Nielsen inventory (no most_recent).

locals {
  addon_resolve = "OVERWRITE"

  cluster_addons = {
    vpc-cni = {
      addon_version               = var.addon_versions["vpc-cni"]
      resolve_conflicts_on_create = local.addon_resolve
      resolve_conflicts_on_update = local.addon_resolve
      before_compute              = true
    }
    coredns = {
      addon_version               = var.addon_versions["coredns"]
      resolve_conflicts_on_create = local.addon_resolve
      resolve_conflicts_on_update = local.addon_resolve
    }
    kube-proxy = {
      addon_version               = var.addon_versions["kube-proxy"]
      resolve_conflicts_on_create = local.addon_resolve
      resolve_conflicts_on_update = local.addon_resolve
    }
    aws-ebs-csi-driver = {
      addon_version               = var.addon_versions["aws-ebs-csi-driver"]
      resolve_conflicts_on_create = local.addon_resolve
      resolve_conflicts_on_update = local.addon_resolve
      service_account_role_arn    = module.ebs_csi_irsa.iam_role_arn
    }
    aws-efs-csi-driver = {
      addon_version               = var.addon_versions["aws-efs-csi-driver"]
      resolve_conflicts_on_create = local.addon_resolve
      resolve_conflicts_on_update = local.addon_resolve
      service_account_role_arn    = module.efs_csi_irsa.iam_role_arn
    }
    eks-pod-identity-agent = {
      addon_version               = var.addon_versions["eks-pod-identity-agent"]
      resolve_conflicts_on_create = local.addon_resolve
      resolve_conflicts_on_update = local.addon_resolve
    }
    cert-manager = {
      addon_version               = var.addon_versions["cert-manager"]
      resolve_conflicts_on_create = local.addon_resolve
      resolve_conflicts_on_update = local.addon_resolve
    }
    kube-state-metrics = {
      addon_version               = var.addon_versions["kube-state-metrics"]
      resolve_conflicts_on_create = local.addon_resolve
      resolve_conflicts_on_update = local.addon_resolve
    }
    metrics-server = {
      addon_version               = var.addon_versions["metrics-server"]
      resolve_conflicts_on_create = local.addon_resolve
      resolve_conflicts_on_update = local.addon_resolve
    }
    prometheus-node-exporter = {
      addon_version               = var.addon_versions["prometheus-node-exporter"]
      resolve_conflicts_on_create = local.addon_resolve
      resolve_conflicts_on_update = local.addon_resolve
    }
  }
}

resource "aws_eks_addon" "this" {
  for_each = local.cluster_addons

  cluster_name                = module.eks.cluster_name
  addon_name                  = each.key
  addon_version               = each.value.addon_version
  resolve_conflicts_on_create = each.value.resolve_conflicts_on_create
  resolve_conflicts_on_update = each.value.resolve_conflicts_on_update
  service_account_role_arn    = try(each.value.service_account_role_arn, null)

  tags = var.tags

  depends_on = [
    module.eks.eks_managed_node_groups,
    module.ebs_csi_irsa,
    module.efs_csi_irsa,
  ]
}
