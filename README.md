# Cloud Deployment Pipeline

A Flask-based application packaged with Docker, with infrastructure and CI/CD configurations for deployment to Kubernetes (k3s) on AWS EC2.

The project demonstrates application containerization, automated testing, Docker image publishing, infrastructure provisioning, and Kubernetes deployment automation.

**Technology Stack:** Python, Flask, Gunicorn, Docker, AWS, Terraform, Kubernetes (k3s), GitHub Actions, Linux, GitHub Container Registry (GHCR).

## Project Architecture

The intended deployment workflow is:

1. Developer pushes code to the `main` branch.
2. GitHub Actions checks out the source code.
3. Python dependencies are installed and application tests are executed.
4. Docker builds the application image.
5. The image is pushed to GitHub Container Registry (GHCR).
6. GitHub Actions authenticates with AWS using OpenID Connect (OIDC).
7. AWS Systems Manager (SSM) sends the deployment command to the EC2 instance.
8. Kubernetes applies the application manifests and checks deployment status.

**Note:** The CI/CD deployment workflow is configured, but successful end-to-end AWS deployment has not yet been validated.

## Project Structure

```text
cloud-deployment-pipeline/
│
├── app/
│   ├── main.py
│   ├── test_main.py
│   └── requirements.txt
│
├── k8s/
│   └── app.yaml
│
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── user_data.sh
│
├── .github/
│   └── workflows/
│       └── deploy.yml
│
├── Dockerfile
├── .dockerignore
├── .gitignore
└── README.md
```

## Application Development

Developed a Flask application with two REST endpoints.

### 1. Home Endpoint

**URL:** `http://localhost:8000/`

Returns application information.

Response:

```json
{
  "service": "cloud-deployment-pipeline",
  "version": "dev"
}
```

### 2. Health Check Endpoint

**URL:** `http://localhost:8000/health`

Checks whether the application is responding.

Response:

```json
{
  "status": "ok"
}
```

The application uses Gunicorn as its WSGI application server.

## Docker Containerization

Created a Dockerfile using the Python 3.12 slim base image to package the Flask application and its dependencies.

The container:
- Installs Flask and Gunicorn dependencies.
- Copies the application code.
- Runs the application using Gunicorn.
- Uses a non-root application user.
- Exposes port 8000.

### Build the Docker Image

```bash
docker build -t cloud-app .
```

### Run the Docker Container

```bash
docker run -d --name cloud-app-container -p 8000:8000 cloud-app
```

### Verify the Running Container

```bash
docker ps
```

### View Container Logs

```bash
docker logs cloud-app-container
```

### Stop and Remove the Container

```bash
docker stop cloud-app-container
docker rm cloud-app-container
```

### Docker Verification Results

Successfully built the Docker image and started the application container locally.

Verified both application endpoints using HTTP requests:

| Endpoint | Result |
|---|---|
| `/` | HTTP 200 OK |
| `/health` | HTTP 200 OK |

Both endpoints returned the expected JSON responses.

**Local Docker containerization and endpoint verification: Successful.**

## Automated Testing

The project includes pytest test cases for:

- Home endpoint response.
- Health-check endpoint response.
- HTTP response and JSON validation.

Run the tests using:

```bash
pip install -r app/requirements.txt pytest
pytest app
```

## AWS Infrastructure Provisioning with Terraform

Terraform configuration is provided to provision the AWS infrastructure.

The configuration includes:

- EC2 instance using Ubuntu 24.04.
- Security group allowing application traffic on port 80.
- IAM role and instance profile for EC2.
- AWS Systems Manager permissions.
- CloudWatch log group for container logs.
- CloudWatch CPU utilization alarm.
- Encrypted EBS root volume.
- IMDSv2 requirement for instance metadata.
- GitHub OIDC provider and deployment IAM role.

The EC2 user-data script installs k3s and configures the CloudWatch Agent.

## Kubernetes Deployment

The Kubernetes manifest (`k8s/app.yaml`) defines:

- Deployment with two application replicas.
- Kubernetes Service to expose the application internally.
- Ingress configuration for HTTP routing.
- Readiness and liveness probes using `/health`.
- CPU and memory requests and limits.
- Application version environment variable.

These configurations are prepared for deployment to a k3s cluster.

## CI/CD Automation with GitHub Actions

The GitHub Actions workflow (`.github/workflows/deploy.yml`) is configured to automate the deployment pipeline.

**Test Job**
- Checks out the repository.
- Sets up Python 3.12.
- Installs dependencies.
- Runs pytest tests.

**Build Job**
- Builds the Docker image.
- Authenticates with GitHub Container Registry.
- Pushes the image to GHCR.

**Deploy Job**
- Authenticates with AWS using GitHub OIDC.
- Uses AWS Systems Manager to execute deployment commands.
- Applies Kubernetes manifests.
- Checks the Kubernetes deployment rollout status.

The workflow uses GitHub repository variables for AWS configuration rather than storing long-lived AWS access keys.

## Deployment Status and Limitations

The project includes the application, Docker configuration, Terraform infrastructure definitions, Kubernetes manifests, and GitHub Actions workflow.

**Verified:**
- Flask application runs locally.
- Docker image builds successfully.
- Docker container starts successfully.
- Home endpoint returns HTTP 200 OK.
- Health endpoint returns HTTP 200 OK.

**Not yet validated:**
- Successful provisioning of the AWS infrastructure.
- Successful end-to-end GitHub Actions deployment to AWS.
- Live application access through the AWS EC2 instance.

The final live AWS deployment could not be validated because of an AWS account activation issue.

## Key Learning Outcomes

- Developing REST endpoints using Flask.
- Containerizing applications using Docker.
- Running applications using Gunicorn.
- Writing automated application tests using pytest.
- Understanding Terraform-based AWS infrastructure provisioning.
- Configuring Kubernetes deployments, services, and health probes.
- Designing CI/CD workflows using GitHub Actions.
- Understanding AWS IAM, OIDC authentication, and Systems Manager.
- Configuring CloudWatch logging and monitoring.

---

**Project:** Cloud Deployment Pipeline  
**Repository:** https://github.com/Meghareddy21/cloud-deployment-pipeline
