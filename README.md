# Platform EKS GitOps

A Kubernetes platform on AWS, built entirely with Terraform. The network, the
EKS cluster and the remote state are all created from code, and the whole
platform can be destroyed and rebuilt in about [your measured minutes] minutes.

## What this builds
- VPC across 2 availability zones with public and private subnets and a
  single NAT gateway (a cost choice for a learning environment)
- EKS cluster (Kubernetes 1.36) using the terraform-aws-modules/eks module,
  with a managed node group of 2 x m7i-flex.large
- Remote Terraform state in S3: versioned, encrypted, public access blocked,
  with state locking
- A demo app deployed from a separate repo (k8s-apps)

## Architecture
[Insert diagram: VPC, 2 AZs, public/private subnets, NAT, EKS, nodes]

## How to run it
1. Prerequisites: AWS account, AWS CLI, Terraform 1.10+, kubectl
2. Create the state bucket: terraform/bootstrap
3. Build the platform: terraform/envs/dev (init, plan, apply)
4. Connect: aws eks update-kubeconfig --name dev-eks --region us-east-1
5. Destroy when finished: terraform destroy

## Cost
About [measured $/hour from your Billing page] while running. I destroy it
after every session. The state bucket costs a few cents a month.

## Security decisions
- Worker nodes live in private subnets
- State is encrypted, versioned and not publicly accessible
- No secrets in Git (.gitignore blocks state files and keys)

## What went wrong, and what I learned
- [Node group failed: instance type not eligible on the AWS Free plan. How I
  found it, and the fix.]
- [Pods Pending: what the Events said, and the fix.]
- [Bad image tag: what I saw, and how I rolled back.]

## What I'd improve next
- Replace the stored IAM access key with GitHub OIDC (Phase 7)
- Tighten IAM permissions (currently AdministratorAccess for learning)
- Restrict the public cluster endpoint, and use one NAT gateway per AZ
- Deploy apps with ArgoCD (GitOps)