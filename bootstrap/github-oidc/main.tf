terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {}
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

# The provider already exists in this account (managed by game-development-repo); an account can only have one.
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

locals {
  account_id = data.aws_caller_identity.current.account_id
  iam_prefix = "arn:aws:iam::${local.account_id}"

  # role name => the only GitHub identity allowed to assume it
  trusted_subjects = {
    "eks-infra-github-deploy" = "repo:${var.github_owner}/eks-infrastructure-iac:environment:aws-production"
    "go-crud-api-github-push" = "repo:${var.github_owner}/go-crud-api:ref:refs/heads/main"
    "go-crud-api-github-helm" = "repo:${var.github_owner}/go-crud-api:environment:aws-production"
  }
}

data "aws_iam_policy_document" "trust" {
  for_each = local.trusted_subjects

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [each.value]
    }
  }
}

resource "aws_iam_role" "github" {
  for_each = local.trusted_subjects

  name               = each.key
  assume_role_policy = data.aws_iam_policy_document.trust[each.key].json
}
