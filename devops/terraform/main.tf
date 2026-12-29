# Verify AWS authentication
data "aws_caller_identity" "current" {}

# VPC networking module
module "vpc" {
  source = "./modules/vpc"

  project_name = var.project_name
  environment  = var.environment

  vpc_cidr             = "10.0.0.0/16"
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
}

# Amazon EKS module
module "eks" {
  source = "./modules/eks"

  project_name    = var.project_name
  environment     = var.environment
  cluster_version = "1.36"

  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  instance_types = ["c7i-flex.large"]
  desired_size   = 2
  min_size       = 1
  max_size       = 3
  disk_size      = 20

  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs

  depends_on = [module.vpc]
}
