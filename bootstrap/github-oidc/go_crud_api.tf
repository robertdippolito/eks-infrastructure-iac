locals {
  api_repository_arn = "arn:aws:ecr:${var.aws_region}:${local.account_id}:repository/${var.api_repository_name}"
}

# Runs on every push to main: build and push one image.
data "aws_iam_policy_document" "api_push" {
  statement {
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:CompleteLayerUpload",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
    ]
    resources = [local.api_repository_arn]
  }
}

resource "aws_iam_role_policy" "api_push" {
  name   = "push-image"
  role   = aws_iam_role.github["go-crud-api-github-push"].id
  policy = data.aws_iam_policy_document.api_push.json
}

# Manual Helm deploy. Kubernetes permissions come from the cluster's EKS access entry.
data "aws_iam_policy_document" "api_helm" {
  statement {
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    actions   = ["ecr:DescribeImages"]
    resources = [local.api_repository_arn]
  }

  statement {
    actions   = ["eks:DescribeCluster"]
    resources = ["arn:aws:eks:${var.aws_region}:${local.account_id}:cluster/${var.cluster_name}"]
  }
}

resource "aws_iam_role_policy" "api_helm" {
  name   = "deploy-helm"
  role   = aws_iam_role.github["go-crud-api-github-helm"].id
  policy = data.aws_iam_policy_document.api_helm.json
}
