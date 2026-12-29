# Infrastructure as Code for an EKS Cluster using Managed Node Groups
A managed node EKS cluster running in a VPC with egress capabilities to a MongoDB database.

<img width="750" alt="ArchitectureDiagram-Youtube drawio" src="./assets/full-architecture.png" />

![image](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)

<a href="https://github.com/robertdippolito/eks-infrastructure-iac/actions/workflows/deploy-k8s-api-infra.yaml">![Deploy K8s API Infrastructure](https://github.com/robertdippolito/eks-infrastructure-iac/actions/workflows/deploy-k8s-api-infra.yaml/badge.svg)</a>

## Table of Contents
- [About](#-about)
- [Getting Started](#-getting-started)
- [Network Architecture](#network-architecture)
- [Cluster Architecture](#cluster-architecture)
- [License](#-license)
- [Contacts](#%EF%B8%8F-contacts)

## 🚀 About
This repository is part of a multi-repository experiment designed to test Kubernetes clusters under load under different scenarios. As much as possible, this cluster was designed to be easily spun up and spun down via Github Actions to optimize cost. Further testing and development on this repository is encouraged, if you notice any issues feel free to open a PR.

Videos related to this repository can be found here:

<a href="https://www.youtube.com/@RobOps101">![image](https://img.shields.io/badge/YouTube-FF0000?style=for-the-badge&logo=youtube&logoColor=white) </a>
## 🔥 Getting Started
This repository is designed to be spun up with very little additional configuration. That being said, there is still a few things that must be set up beforehand. This section describes those things. 
> [!IMPORTANT]
> Running a managed node EKS cluster with 2 nodes (t3.mediums) and an ingress through CloudFront and a network load balancer will cost approximately $3.00 per day (if idle). Please remember to spin down your resources when you're done testing. If you're using the remote workflow (Github Actions) make sure you correctly configure a remote backend or destroying will be messy.
### Prerequisites 
Set up your repo secrets (alternately, you can define these locally)
|Repo Secret Key|Description|
|:-|:-|
|AWS_DEPLOY_ROLE_ARN|Role assumed through GitHub OIDC. Create it with [bootstrap/github-oidc](bootstrap/github-oidc/README.md)|
|TF_VAR_CLUSTER_ADMIN_USER_NAME|IAM user that needs `kubectl` access from a local machine|
|AWS_REGION|The region that your profile will assume|

### Standalone Infrastructure
To stay true to the initial design principal (easy to spin up and down), the following AWS resources **already** should already exist in your cluster. 
|AWS Resource|Description|Configuration|
|:-|:-|:-|
|ECR Repository|Used to host the images of our API|Default configuration|
|DNS Hosted Zone|Used to house our DNS records and manage our certificates|This becomes annoying to deploy each time due to the DNS validation that needs to occur each time which creates inconsistent applys|

In addition to having an AWS account with credentials you'll need a domain name. For the experiments in this lab we use the api.anytimeagile.com domain. This is a purchased asset that is configured within our hosted zone. This is not a required step. The lab can be stood up without one, your api would just be served via http instead of https (there may be some CloudFront config changes required)
### TFVars
|Variable|Example Value|Commentary|
|:-|:-|:-|
|backend_bucket|terraform-state-bucket-api|The name of the remote state bucket|
|backend_bucket_key|eks-iac|The key used to store the state `<key>/terraform.tfstate`|
|cluster_name|my-eks-cluster|The name assigned to your EKS cluster|
|node_group_name|my-eks-managed-nodes|The name assigned to your EKS managed node group|
|ec2_ssh_key|eks-kvp|The name of your key value pair for your EC2 machines|
|aliases|yourdomain.com|The domain you want to redirect to your CloudFront|
|zone_name|yourdomain.com|The domain assigned to your hosted zone|
|domain_name|api.yourdomain.com|The specific prefix you want to redirect from e.g. api.yourdomain.com|
|external_secrets_namespace|external-secrets|Namespace where the External Secrets service account runs|
|external_secrets_service_account_name|external-secrets|Service account trusted by IRSA|
|external_secrets_role_name|external-secrets-irsa-role|IAM role name for External Secrets IRSA|
|create_external_secrets_policy|true|Create `external-secrets-policy` in Terraform|
|external_secrets_policy_name|external-secrets-policy|Name for the Terraform-managed policy|
|external_secrets_policy_resources|`["*"]`|Resources the policy can read from|
|external_secrets_policy_arns|arn list|Optional extra policies to attach to the External Secrets role|

An example file named `terraform.tfvars.example` is provided with these values pre-populated.

### External Secrets IRSA (automated)
This Terraform stack now creates the EKS IAM OIDC provider and an External Secrets IRSA role as part of `terraform apply`.

After apply, annotate the Kubernetes service account with the output role ARN:

```bash
kubectl annotate serviceaccount external-secrets \
  -n external-secrets \
  eks.amazonaws.com/role-arn="$(terraform output -raw external_secrets_role_arn)" \
  --overwrite
```

## Network Architecture
<img width="750" alt="network-only drawio" src="./assets/vpc-architecture.png" />

## Cluster Architecture
<img width="750" alt="k8s-resources drawio" src="./assets/ingress-architecture.png" />

## 📃 License 
As much as possible I'd like to encourage participation and collaboration. This code is open-source software licensed under [Apache 2.0 License](https://github.com/gowebly/gowebly/blob/main/LICENSE), created and supported by [Robert D'Ippolito](https://robertdippolito.me) for people and robots.

<a href="https://github.com/gowebly/gowebly/blob/main/LICENSE">![License](https://img.shields.io/badge/license-Apache_2.0-red?style=for-the-badge&logo=none)</a>

## 🗨️ Contacts
The best way to get in touch is via a Github issue or PR. You can also get in touch via my blog here: [https://robertdippolito.me](https://robertdippolito.me/)
