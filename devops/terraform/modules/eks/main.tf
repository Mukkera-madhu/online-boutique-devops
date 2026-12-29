# Amazon EKS cluster
resource "aws_eks_cluster" "main" {
  name     = "${local.name}-eks"
  role_arn = aws_iam_role.cluster.arn
  version  = var.cluster_version

  # Kubernetes network configuration
  vpc_config {
    subnet_ids = concat(
      var.public_subnet_ids,
      var.private_subnet_ids
    )

    endpoint_private_access = true
    endpoint_public_access  = true

    public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  }

  # Kubernetes authentication
  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = true
  }

  # Avoid extended Kubernetes support charges
  upgrade_policy {
    support_type = "STANDARD"
  }

  # Ensure IAM permissions exist before cluster creation
  depends_on = [
    aws_iam_role_policy_attachment.cluster
  ]

  tags = {
    Name = "${local.name}-eks"
  }
}