# EKS managed worker node group
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${local.name}-workers"
  node_role_arn   = aws_iam_role.node.arn

  subnet_ids = var.public_subnet_ids

  version        = var.cluster_version
  instance_types = var.instance_types
  capacity_type  = "ON_DEMAND"
  ami_type       = "AL2023_x86_64_STANDARD"
  disk_size      = var.disk_size

  # Worker node scaling configuration
  scaling_config {
    desired_size = var.desired_size
    min_size     = var.min_size
    max_size     = var.max_size
  }

  # Controlled rolling updates
  update_config {
    max_unavailable = 1
  }

  labels = {
    environment = var.environment
    workload    = "microservices"
  }

  # Ensure IAM permissions are attached
  depends_on = [
    aws_iam_role_policy_attachment.node_worker,
    aws_iam_role_policy_attachment.node_ecr,
    aws_iam_role_policy_attachment.node_cni
  ]

  tags = {
    Name = "${local.name}-workers"
  }
}