# Create an AWS EC2 instance using Terraform + GitHub Actions

This beginner project creates an Amazon Linux 2023 EC2 instance, installs Apache,
and serves a small web page. A GitHub Actions workflow runs Terraform:
- Pull request to `main`: format, validate, and plan only.
- Push/merge to `main`: plan and apply.
- Manual run: runs plan; it does not apply unless it is a push to `main`.

## 1. Prerequisites

- AWS account and permissions to create EC2, security groups, and an S3 state bucket.
- GitHub account and a repository for this project.
- Terraform installed locally (optional but useful for testing).
- AWS region: `ap-south-1` (Mumbai) by default.

## 2. Create remote Terraform state bucket

Terraform state contains infrastructure details, so store it remotely and do not
commit it to GitHub.

In the AWS Console, open S3 and create a globally unique bucket, for example
`deepak-terraform-state-123456789012`. Choose the same region (`ap-south-1`),
keep Block Public Access enabled, and enable bucket versioning and default
encryption. Do not make the bucket public.

Edit `versions.tf` and replace:
`REPLACE_WITH_YOUR_UNIQUE_TF_STATE_BUCKET`
with your exact bucket name. Commit this change.

The S3 backend uses `use_lockfile = true` for state locking. The GitHub role
needs access to this bucket and its `ec2-demo/terraform.tfstate` object.

## 3. Configure GitHub OIDC in AWS (recommended; no access keys)

In AWS IAM, create an Identity Provider:
- Provider type: OpenID Connect
- Provider URL: `https://token.actions.githubusercontent.com`
- Audience: `sts.amazonaws.com`

Create an IAM role for GitHub Actions. Use a trust relationship like below,
replacing `YOUR_GITHUB_ORG_OR_USERNAME` and `YOUR_REPOSITORY`:

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {
      "Federated": "arn:aws:iam::YOUR_ACCOUNT_ID:oidc-provider/token.actions.githubusercontent.com"
    },
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
      },
      "StringLike": {
        "token.actions.githubusercontent.com:sub": "repo:YOUR_GITHUB_ORG_OR_USERNAME/YOUR_REPOSITORY:ref:refs/heads/main"
      }
    }
  }]
}
```

For a learning lab, attach an IAM policy that permits the Terraform operations
used here: EC2 instance and security-group describe/create/update/delete,
EC2 tag operations, SSM parameter read, and S3 state-object read/write/delete
plus `s3:ListBucket` on the state bucket. Also allow the required EC2 network
describes and `iam:Get*` only if your environment requires them. Scope resources
to your lab where practical. Avoid `AdministratorAccess` for real projects.
The exact least-privilege policy depends on existing VPC/network resources and
your AWS account setup.

Copy the role ARN. In GitHub repository:
Settings -> Secrets and variables -> Actions -> New repository secret
- Name: `AWS_ROLE_TO_ASSUME`
- Value: the IAM role ARN

Do not add AWS access keys to the repository.

## 4. Push project to GitHub

Create a repository, for example `terraform-ec2-github-actions`.
Upload/push all project files, including the `.github/workflows/terraform.yml`
folder. Ensure your default branch is `main`.

Example commands from this project directory:

```bash
git init
git add .
git commit -m "Create EC2 using Terraform and GitHub Actions"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/terraform-ec2-github-actions.git
git push -u origin main
```

## 5. Run and verify

Open GitHub -> repository -> Actions -> `Terraform EC2`.
Check the workflow logs. After a successful apply, Terraform outputs the
instance ID, public IP, and website URL in the job logs (the output values
are available in Terraform's apply output). Open the website URL after
cloud-init/user-data has completed.

## 6. Destroy resources to avoid AWS charges

When finished, run locally from this project folder after configuring AWS CLI
credentials and the same backend:

```bash
terraform init
terraform destroy
```

Review the destroy plan and type `yes`. Also remove the S3 bucket only after
the Terraform state is no longer needed. EC2, EBS, and data transfer can incur
charges; check the AWS pricing for your region.

## Troubleshooting

- `Error acquiring the state lock`: check the S3 bucket permissions and whether
  another Terraform run is active.
- `AccessDenied` on `AssumeRoleWithWebIdentity`: check the GitHub OIDC provider,
  role trust policy subject, and `AWS_ROLE_TO_ASSUME` secret.
- `No default VPC`: create/select a default VPC or modify the Terraform config
  to use your own VPC and subnet.
- Website not opening: verify the EC2 instance is running, port 80 is allowed,
  and wait for user-data to finish.
- SSH is disabled by default. If you enable it, set your own public IP as `/32`
  and provide an existing EC2 key pair name. Never open SSH to `0.0.0.0/0`.
