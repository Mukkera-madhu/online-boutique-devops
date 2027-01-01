# End-to-End CI/CD Pipeline for Cloud-Native Applications

## Project Overview

Designed and implemented an end-to-end DevOps solution for Online Boutique, an open-source microservices-based e-commerce application developed by Google.

The project demonstrates containerisation, automated CI/CD, infrastructure as code, cloud deployment, container security, monitoring and automated failure recovery.

## Technology Stack

| Category | Technologies |
|---|---|
| Version Control | Git, GitHub |
| Containerisation | Docker, Docker Compose |
| CI/CD | Jenkins |
| Cloud Platform | AWS |
| Container Registry | Amazon ECR |
| Orchestration | Kubernetes, Amazon EKS |
| Infrastructure as Code | Terraform |
| Security | Trivy, AWS IAM, Kubernetes RBAC |
| Monitoring | Prometheus, Grafana |
| Load Testing | Locust |
| Package Management | Helm |
| Automation | Shell Scripting, PowerShell |

## System Architecture

[View detailed architecture diagram](docs/architecture.md)

## Key Implementations

### 1. Containerisation

- Developed custom multi-stage Dockerfiles for 11 microservices.
- Configured non-root container execution.
- Implemented Docker networking and service communication.
- Orchestrated the local application using Docker Compose.

### 2. Continuous Integration

- Configured Jenkins to detect GitHub changes through SCM polling.
- Automated Docker image builds and configuration validation.
- Integrated Trivy vulnerability scanning.
- Automated service health checks and Locust load testing.
- Archived integration logs and security reports.

![Jenkins CI Pipeline](docs/screenshots/11-jenkins-ci-pipeline.png)

### 3. Infrastructure as Code

- Developed reusable Terraform modules for AWS VPC and EKS.
- Configured public and private subnets across two availability zones.
- Provisioned an EKS managed node group with two EC2 worker nodes.
- Configured IAM roles and restricted cluster endpoint access.

![EKS Cluster](docs/screenshots/01-eks-cluster.png)

![EKS Worker Nodes](docs/screenshots/02-eks-worker-nodes.png)

### 4. Continuous Deployment

- Published container images to Amazon ECR.
- Configured immutable image tags using Git commit identifiers and Jenkins build numbers.
- Automated Kubernetes rolling deployments through Jenkins.
- Implemented namespace-scoped deployment permissions using RBAC.
- Used temporary AWS IAM credentials for cloud operations.

![Amazon ECR](docs/screenshots/03-ecr-repositories.png)

![Jenkins CD Pipeline](docs/screenshots/12-jenkins-cd-pipeline.png)

### 5. Kubernetes Orchestration

- Deployed 10 application microservices and Redis.
- Configured Kubernetes Deployments and ClusterIP Services.
- Implemented startup, readiness and liveness probes.
- Configured CPU and memory requests and limits.
- Configured frontend Horizontal Pod Autoscaling.

![Kubernetes Pods](docs/screenshots/04-kubernetes-pods.png)

![Kubernetes Deployments](docs/screenshots/05-kubernetes-deployments.png)

![Horizontal Pod Autoscaling](docs/screenshots/06-horizontal-pod-autoscaling.png)

### 6. Automated Rollback

- Captured existing deployment image versions before updates.
- Implemented automatic rollback when deployment validation fails.
- Simulated a deployment failure using an invalid container image.
- Verified restoration of the previous working application version.

![Automatic Rollback](docs/screenshots/13-automatic-rollback.png)

### 7. Monitoring and Observability

- Installed Prometheus and Grafana using Helm.
- Configured Kubernetes infrastructure monitoring.
- Developed a custom Grafana dashboard.
- Visualised CPU usage, memory consumption, pod availability, container restarts and frontend replica counts.

![Prometheus Targets](docs/screenshots/07-prometheus-targets.png)

![Grafana Dashboard](docs/screenshots/08-grafana-dashboard.png)

### 8. Container Security

- Integrated Trivy scanning into the Jenkins pipeline.
- Implemented a security gate that blocks critical vulnerabilities.
- Remediated vulnerable operating system packages and unnecessary runtime dependencies.
- Archived individual vulnerability reports for all 11 custom images.

During manual remediation scans, high-severity findings were reduced from 89 to 3, representing a 96.6% reduction. No critical vulnerabilities were reported in those scans.

![Trivy Reports](docs/screenshots/14-trivy-security-reports.png)

## Performance Testing

Executed a two-minute Locust load test against the application deployed on Amazon EKS.

| Metric | Result |
|---|---|
| Simulated Users | 10 |
| Total Requests | 301 |
| Failed Requests | 0 |
| Average Response Time | 16 ms |
| Median Response Time | 16 ms |
| 95th Percentile | 22 ms |
| 99th Percentile | 28 ms |
| Maximum Response Time | 40 ms |
| Throughput | 2.54 requests/sec |

These results represent a controlled development-environment test rather than a production capacity benchmark.

![EKS Load Testing](docs/screenshots/15-eks-load-testing.png)

## Application Validation

Validated the following application functionality:

- Product catalogue and product details.
- Product recommendations.
- Currency conversion.
- Shopping cart and quantity updates.
- Simulated payment and checkout.
- Order confirmation and tracking.

![Application Homepage](docs/screenshots/09-application-homepage.png)

![Order Confirmation](docs/screenshots/10-order-confirmation.png)

## Repository Structure

```text
online-boutique-devops/
├── src/
├── devops/
│   ├── aws/
│   ├── docker/
│   ├── jenkins/
│   ├── kubernetes/
│   ├── terraform/
│   ├── docs/
│   │   ├── screenshots/
│   │   └── architecture.md
│   └── README.md
├── compose.yaml
└── Jenkinsfile
```

## Running Locally

Prerequisites:

- Git
- Docker
- Docker Compose

Clone the repository:

```bash
git clone -b devops-setup https://github.com/Mukkera-madhu/online-boutique-devops.git
cd online-boutique-devops
```

Build and start the application:

```bash
docker compose up -d --build
```

Access the application:

http://localhost:8081

Stop the application:

```bash
docker compose down
```

## AWS Resource Management

The AWS infrastructure was provisioned, deployed, tested and subsequently destroyed to avoid unnecessary cloud costs.

- Successfully provisioned and destroyed 20 Terraform-managed resources.
- Verified removal of the EKS cluster, EC2 instances and EBS volumes.
- Removed stored ECR images while retaining repository configurations.

Future cloud deployments require infrastructure recreation, renewed credentials, image publishing and updated Kubernetes image references.

## Project Limitations and Future Improvements

- HPA configuration was validated, but actual scale-up remains unverified.
- Implement workload-based authentication for unattended cloud deployments.
- Introduce Terraform remote state management.
- Add application-level metrics and alerting.
- Introduce immutable local build tags and additional automated functional tests.
- Validate the complete cloud deployment pipeline after security scanning integration.

## Original Application and Attribution

This project uses the open-source Online Boutique application:

https://github.com/GoogleCloudPlatform/microservices-demo

The original application was developed by Google and is distributed under the Apache 2.0 licence.

My contributions focus on the DevOps infrastructure, containerisation, CI/CD automation, cloud deployment, security, monitoring and operational validation.

## Author

**Madhu Kiran Mukkera**

Graduate DevOps and Cloud Engineering Portfolio

GitHub: https://github.com/Mukkera-madhu
