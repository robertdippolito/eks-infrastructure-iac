variable "aws_region" {
  description = "The AWS region to deploy resources"
  default     = "us-east-1"
}

variable "project_name" {
  description = "The name of the project."
  type        = string
  default     = "My Project"
}

variable "environment" {
  description = "Deployment environment"
  default     = "development"
}

variable "backend_bucket" {
  description = "S3 bucket for storing Terraform state"
  type        = string
}

variable "backend_bucket_key" {
  description = "Key prefix within the state bucket"
  type        = string
}

variable "dynamodb_table" {
  description = "DynamoDB table used for state locking"
  type        = string
  default     = "terraform-locks"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "node_group_name" {
  description = "Name of the EKS managed node group"
  type        = string
}

variable "repo_name" {
  description = "Name of the ECR repository"
  type        = string
}

variable "ec2_ssh_key" {
  description = "SSH key pair name for EC2 instances"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones to use"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "aliases" {
  description = "Domain aliases for the CloudFront distribution"
  type        = list(string)
}

variable "zone_name" {
  description = "Route53 hosted zone name"
  type        = string
}

variable "zone_comment" {
  description = "Optional comment for the hosted zone"
  type        = string
  default     = ""
}

variable "domain_name" {
  description = "Fully qualified domain name for the API"
  type        = string
}

variable "oidc_audience" {
  description = "OIDC audience for IAM web identity trust."
  type        = string
  default     = "sts.amazonaws.com"
}

variable "external_secrets_namespace" {
  description = "Namespace where external-secrets service account runs."
  type        = string
  default     = "external-secrets"
}

variable "external_secrets_service_account_name" {
  description = "Service account name used by external-secrets."
  type        = string
  default     = "external-secrets"
}

variable "external_secrets_role_name" {
  description = "Optional role name override for the external-secrets IRSA role."
  type        = string
  default     = null
}

variable "create_external_secrets_policy" {
  description = "Create the external-secrets IAM policy in Terraform."
  type        = bool
  default     = true
}

variable "external_secrets_policy_name" {
  description = "Name of the external-secrets IAM policy."
  type        = string
  default     = "external-secrets-policy"
}

variable "external_secrets_policy_description" {
  description = "Description for the external-secrets IAM policy."
  type        = string
  default     = "Allows external-secrets to read from AWS Secrets Manager and SSM Parameter Store."
}

variable "external_secrets_policy_resources" {
  description = "Resource ARNs allowed by the external-secrets IAM policy."
  type        = list(string)
  default     = ["*"]
}

variable "external_secrets_policy_arns" {
  description = "Additional policy ARNs to attach to the external-secrets role."
  type        = list(string)
  default     = []
}

variable "cluster_admin_role_names" {
  description = "IAM roles that get cluster-admin access. Both are created in bootstrap/github-oidc."
  type        = list(string)
  default     = ["eks-infra-github-deploy", "go-crud-api-github-helm"]
}

variable "cluster_admin_user_name" {
  description = "IAM user that gets cluster-admin access from a local machine. Leave empty for none."
  type        = string
  default     = ""
}
