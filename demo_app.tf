resource "helm_release" "demo_app" {
  count = var.deploy_demo_app ? 1 : 0

  name             = "demo-app"
  chart            = "${path.module}/../apps/demo-app"
  namespace        = "demo-app"
  create_namespace = true
  wait             = true
  timeout          = 300

  values = [
    file("${path.module}/../apps/demo-app/values.yaml")
  ]

  depends_on = [
    aws_eks_addon.this,
    module.eks.eks_managed_node_groups,
  ]
}
