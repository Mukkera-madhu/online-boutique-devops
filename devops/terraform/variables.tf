variable "aws_region" {
  description = "AWS region for infrastructure deployment"
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Name of the DevOps project"
  type        = string
  default     = "online-boutique"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}
variable "cluster_endpoint_public_access_cidrs" {
  description = "Trusted IP ranges for Kubernetes API access"
  type        = list(string)
}