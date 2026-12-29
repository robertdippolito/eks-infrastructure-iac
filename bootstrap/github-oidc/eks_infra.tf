# Builds the VPC, cluster, load balancer, CloudFront, and DNS, so it needs broad access outside IAM.
resource "aws_iam_role_policy_attachment" "eks_infra_power_user" {
  role       = aws_iam_role.github["eks-infra-github-deploy"].name
  policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
}

# IAM access is limited to the roles, policy, and OIDC provider this stack manages.
data "aws_iam_policy_document" "eks_infra_iam" {
  statement {
    sid = "ManageStackRoles"
    actions = [
      "iam:CreateRole",
      "iam:DeleteRole",
      "iam:GetRole",
      "iam:ListAttachedRolePolicies",
      "iam:ListInstanceProfilesForRole",
      "iam:ListRolePolicies",
      "iam:TagRole",
      "iam:UntagRole",
      "iam:UpdateAssumeRolePolicy",
      "iam:UpdateRole",
      "iam:UpdateRoleDescription",
    ]
    resources = concat(local.eks_service_roles, local.external_secrets_roles)
  }

  statement {
    sid       = "AttachEksPolicies"
    actions   = ["iam:AttachRolePolicy", "iam:DetachRolePolicy"]
    resources = local.eks_service_roles

    condition {
      test     = "ArnEquals"
      variable = "iam:PolicyARN"
      values = [
        "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy",
        "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
        "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
        "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
      ]
    }
  }

  statement {
    sid       = "AttachExternalSecretsPolicy"
    actions   = ["iam:AttachRolePolicy", "iam:DetachRolePolicy"]
    resources = local.external_secrets_roles

    condition {
      test     = "ArnEquals"
      variable = "iam:PolicyARN"
      values   = [local.external_secrets_policy]
    }
  }

  statement {
    sid       = "PassEksRoles"
    actions   = ["iam:PassRole"]
    resources = local.eks_service_roles

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["eks.amazonaws.com", "ec2.amazonaws.com"]
    }
  }

  statement {
    sid = "ManageExternalSecretsPolicy"
    actions = [
      "iam:CreatePolicy",
      "iam:CreatePolicyVersion",
      "iam:DeletePolicy",
      "iam:DeletePolicyVersion",
      "iam:GetPolicy",
      "iam:GetPolicyVersion",
      "iam:ListPolicyVersions",
      "iam:TagPolicy",
      "iam:UntagPolicy",
    ]
    resources = [local.external_secrets_policy]
  }

  statement {
    sid = "ManageClusterOidcProvider"
    actions = [
      "iam:AddClientIDToOpenIDConnectProvider",
      "iam:CreateOpenIDConnectProvider",
      "iam:DeleteOpenIDConnectProvider",
      "iam:GetOpenIDConnectProvider",
      "iam:RemoveClientIDFromOpenIDConnectProvider",
      "iam:TagOpenIDConnectProvider",
      "iam:UntagOpenIDConnectProvider",
      "iam:UpdateOpenIDConnectProviderThumbprint",
    ]
    resources = ["${local.iam_prefix}:oidc-provider/oidc.eks.${var.aws_region}.amazonaws.com/*"]
  }
}

resource "aws_iam_role_policy" "eks_infra_iam" {
  name   = "manage-stack-iam"
  role   = aws_iam_role.github["eks-infra-github-deploy"].id
  policy = data.aws_iam_policy_document.eks_infra_iam.json
}

locals {
  eks_service_roles = [
    "${local.iam_prefix}:role/eks-cluster-role",
    "${local.iam_prefix}:role/${var.cluster_name}-worker-role",
  ]
  # The workflow uses the default name; local runs may set external-secrets-irsa-role.
  external_secrets_roles = [
    "${local.iam_prefix}:role/${var.cluster_name}-external-secrets-role",
    "${local.iam_prefix}:role/external-secrets-irsa-role",
  ]
  external_secrets_policy = "${local.iam_prefix}:policy/external-secrets-policy"
}
