module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.31"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  cluster_endpoint_public_access       = true
  cluster_endpoint_private_access      = true
  cluster_endpoint_public_access_cidrs = ["49.47.129.11/32"]
  cluster_enabled_log_types            = ["api", "audit", "authenticator", "controllerManager", "scheduler"]


  enable_cluster_creator_admin_permissions = true
  enable_irsa                              = true

  # Add-ons installed after IRSA roles exist (see addons.tf)
  cluster_addons = {}

  eks_managed_node_groups = {
    ng_1 = {
      # Keep workers on the same minor as the control plane on create.
      cluster_version = var.cluster_version

      name           = "ng-1"
      instance_types = var.node_instance_types
      desired_size   = var.node_desired_size
      min_size       = var.node_min_size
      max_size       = var.node_max_size

      subnet_ids = module.vpc.private_subnets

      labels = {
        role = "worker"
      }
    }
  }

  tags = var.tags
}
