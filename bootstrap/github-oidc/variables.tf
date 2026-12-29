variable "aws_region" {
  description = "Region the cluster and image repository live in."
  type        = string
  default     = "us-east-1"
}

variable "github_owner" {
  description = "GitHub account that owns the trusted repositories."
  type        = string
  default     = "robertdippolito"
}

variable "cluster_name" {
  description = "EKS cluster name. Must match cluster_name in the main stack."
  type        = string
  default     = "my-eks-cluster"
}

variable "api_repository_name" {
  description = "ECR repository the API image is pushed to."
  type        = string
  default     = "api/my-repo-dev"
}
