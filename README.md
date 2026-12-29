# Cloud Deployment Pipeline

A Flask application packaged with Docker, with infrastructure and CI/CD configuration for deployment to Kubernetes (k3s) on AWS EC2.

**Configured deployment flow:** Push to `main` → Run tests → Build and push Docker image to GitHub Container Registry (GHCR) → Deploy through AWS Systems Manager (SSM).

**Tech Stack:** Python, Flask, AWS, Terraform, Docker, Kubernetes, GitHub Actions, Linux.

## Features

- Flask application with home and health-check endpoints.
- Docker-based application containerization.
- Pytest tests for application endpoints.
- Terraform configuration for AWS infrastructure, IAM roles, security groups, and CloudWatch monitoring.
- Kubernetes deployment with two replicas, readiness probes, liveness probes, and resource limits.
- GitHub Actions CI/CD workflow for automated testing, image building, and deployment.
- GitHub OIDC authentication configuration for AWS access without storing long-lived AWS access keys.

## Project Structure

```text
cloud-deployment-pipeline/
├── app/
│   ├── main.py
│   ├── test_main.py
│   └── requirements.txt
├── k8s/
│   └── app.yaml
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── user_data.sh
├── .github/
│   └── workflows/
│       └── deploy.yml
├── Dockerfile
├── .dockerignore
├── .gitignore
└── README.md
```

## Run Locally

Build the Docker image:

```bash
docker build -t cloud-app .
```

Run the container:

```bash
docker run -p 8000:8000 cloud-app
```

### Application Endpoints

**Home endpoint**

URL: http://localhost:8000/

Expected response:

```json
{
  "service": "cloud-deployment-pipeline",
  "version": "dev"
}
```

**Health-check endpoint**

URL: http://localhost:8000/health

Expected response:

```json
{
  "status": "ok"
}
```

These localhost URLs are accessible on the machine running the application while the container is running.

## Run Tests

Install dependencies:

```bash
pip install -r app/requirements.txt pytest
```

Execute tests:

```bash
pytest app
```

## AWS Infrastructure and Deployment

The project includes Terraform configurations for:

- AWS EC2 infrastructure.
- IAM roles and instance profiles.
- Security group configuration.
- CloudWatch log group and CPU utilization alarm.
- AWS Systems Manager access.
- GitHub Actions OIDC authentication.

The Kubernetes manifests configure the application deployment, service, ingress, health probes, and resource limits.

The GitHub Actions workflow is configured to run tests, build and push the Docker image to GHCR, and deploy Kubernetes manifests through AWS SSM when the required AWS configuration is available.

**Deployment status:** The infrastructure and deployment pipeline are configured, but a successful end-to-end live AWS deployment has not yet been validated because of an AWS account activation issue.

AWS deployment requires an active AWS account, the appropriate IAM permissions, Terraform configuration, and GitHub Actions variables:

- `AWS_ROLE_ARN`
- `AWS_REGION`
- `INSTANCE_ID`

AWS charges may apply when provisioning infrastructure. Use `terraform destroy` to remove resources when they are no longer required.

## Monitoring and Troubleshooting

CloudWatch configuration is included for application logging and EC2 CPU monitoring.

Useful Kubernetes commands:

```bash
sudo k3s kubectl get pods
```

```bash
sudo k3s kubectl describe pod <name>
```

