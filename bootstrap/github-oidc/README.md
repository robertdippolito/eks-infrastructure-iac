# GitHub OIDC Roles

Creates the AWS roles that GitHub Actions uses instead of stored access keys. Each run gets temporary credentials, and each role trusts exactly one repo and one branch or environment.

| Role | Trusted by | Can do |
|---|---|---|
| `eks-infra-github-deploy` | `eks-infrastructure-iac`, `aws-production` environment | Deploy this repo's stack |
| `go-crud-api-github-push` | `go-crud-api`, `main` branch | Push the API image |
| `go-crud-api-github-helm` | `go-crud-api`, `aws-production` environment | Deploy Helm charts to the cluster |

Run this from your own machine, never from GitHub Actions: a workflow shouldn't be able to change its own permissions. It keeps its own state, so destroying the cluster doesn't remove the roles.

```bash
cd bootstrap/github-oidc
terraform init \
  -backend-config=../../backend-config.tfbackend \
  -backend-config="key=bootstrap/github-oidc/terraform.tfstate"
terraform plan
terraform apply
terraform output role_arns
```

The GitHub OIDC provider must already exist in the AWS account. Here it's managed by `game-development-repo`.

## Protect the environment first

If the `aws-production` environment doesn't exist, GitHub creates it **without any protection** on the first run. Create it in both repos before merging, under **Settings > Environments**:

- Required reviewer: yourself
- Deployment branches: `main` only

## Known limit

`eks-infra-github-deploy` has `PowerUserAccess`, plus control of the external-secrets role and policy. Someone who could change `main` and get a run approved could still do serious damage. The approval step is the main safeguard, so read the diff before approving.
