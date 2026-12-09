# Runbook: changing infrastructure

## Environments

| Environment | Purpose | GitHub environment | Approval |
|---|---|---|---|
| dev | Day-to-day work | `dev-apply` | Owner |
| stage | Pre-production validation | `stage-apply` | Owner |
| prod | Production | `prod-apply` | Owner plus a 5 minute wait (on a team: two reviewers) |

Each environment has its own Terraform state file and its own AWS role. A role trusts only its own GitHub environment, so approving stage can never give prod access.

## Making a change

1. Create a branch. Edit `terraform/envs/<env>` or the shared `terraform/modules/platform`.
2. Open a pull request. CI runs: format check, validate (all environments), Checkov, and a read-only plan for every environment.
3. Read the plan output. Look for destroys and replacements.
4. Merge when all checks are green.
5. Run **Actions, terraform-apply** on `main`: choose the environment, run `plan` first, then `apply`.
6. Approve the deployment when the environment gate asks.
7. Verify, and record screenshots or notes in the PR.

Promote in order: dev, then stage, then prod. A change to the shared module is tested in dev and stage before prod.

## Rollback

Revert the pull request in Git and apply again. Terraform state history is kept for 90 days through S3 versioning.

## What the pipeline will not do

- Destroy prod. The job is skipped.
- Run from any branch except `main`.
- Hold any long-lived AWS credentials. It logs in with short-lived OIDC tokens.

## Emergency access

A local admin user exists for break-glass use. Any change made this way needs a follow-up pull request that records it, and the plan should show no drift. Planned improvement: replace the access key with IAM Identity Center.

## Cost safety

Destroy dev and stage clusters after every session and confirm in the AWS console. A budget alert is set.