variable "region" {
  type        = string
  description = "AWS region for the lab cluster"
  default     = "ap-south-1"
}

variable "cluster_name" {
  type        = string
  description = "EKS cluster name"
  default     = "nielsen-eks-upgrade-poc"
}

variable "cluster_version" {
  type        = string
  description = "EKS control plane version (one minor at a time for upgrades)"
  default     = "1.31"
}

variable "vpc_cidr" {
  type    = string
  default = "10.60.0.0/16"
}

variable "node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_min_size" {
  type    = number
  default = 1
}

variable "node_max_size" {
  type    = number
  default = 3
}

variable "deploy_demo_app" {
  type        = bool
  description = "Install demo-app Helm release via Terraform"
  default     = false
}

variable "addon_versions" {
  type        = map(string)
  description = "Pinned EKS managed add-on versions (Nielsen baseline)"
  default = {
    "vpc-cni"                    = "v1.23.3-eksbuild.1"
    "coredns"                    = "v1.11.4-eksbuild.104"
    "kube-proxy"                 = "v1.31.14-eksbuild.76"
    "aws-ebs-csi-driver"         = "v1.68.0-eksbuild.1"
    "aws-efs-csi-driver"         = "v3.6.0-eksbuild.1"
    "eks-pod-identity-agent"     = "v1.5.0-eksbuild.3"
    "cert-manager"               = "v1.19.6-eksbuild.13"
    "kube-state-metrics"         = "v2.20.0-eksbuild.11"
    "metrics-server"             = "v0.8.1-eksbuild.24"
    "prometheus-node-exporter"   = "v1.12.1-eksbuild.12"
  }
}

variable "tags" {
  type = map(string)
  default = {
    Project   = "nielsen-eks-upgrade-poc"
    ManagedBy = "terraform"
    Purpose   = "upgrade-lab"
  }
}
