# Cloud Deployment Pipeline

A Flask service, packaged with Docker and deployed to Kubernetes (k3s) on AWS EC2.

**Flow:** push to `main` → tests → Docker image pushed to GHCR → deployed through AWS SSM

**Stack:** AWS, Terraform, Docker, Kubernetes, GitHub Actions, Linux, Python

- Terraform creates the server, security group, IAM roles, log group and CPU alarm.
- GitHub Actions uses OIDC, so no AWS keys are stored. No SSH port is open.
- Container logs go to CloudWatch (`/cloud-app/containers`).

## Run locally
    docker build -t cloud-app .
    docker run -p 8000:8000 cloud-app
Open http://localhost:8000/health

## Deploy
You need an AWS account, the AWS CLI (after `aws configure`), Terraform and Git.
**AWS charges may apply. Run `terraform destroy` when you finish.**

1. Create an empty public GitHub repo named `cloud-deployment-pipeline`.
2. Create the infrastructure, then wait about 5 minutes for the server to set up:

       cd terraform
       terraform init
       terraform apply

3. In the repo, open Settings → Secrets and variables → Actions → Variables. Add:
   - `AWS_ROLE_ARN` = the `deploy_role_arn` output
   - `AWS_REGION` = `ap-south-1`
   - `INSTANCE_ID` = the `instance_id` output
4. Push this folder (including `.github`) to the `main` branch.
5. The first deploy is expected to fail because the image is private. Open the package's settings on GitHub,
   make it public, then use "Re-run failed jobs".
6. Open the `app_url` output (http, not https).

## Troubleshooting
- OIDC provider "already exists": import it with
  `terraform import aws_iam_openid_connect_provider.github <its ARN>`
- Server setup log: connect with EC2 Session Manager, then `sudo cat /var/log/cloud-init-output.log`
- Pods: `sudo k3s kubectl get pods` and `sudo k3s kubectl describe pod <name>`
