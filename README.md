# Online Boutique — DevOps Engineering Project

**End-to-End CI/CD Pipeline for Cloud-Native Applications**

Implemented by **Madhu Kiran Mukkera**

An end-to-end DevOps implementation using AWS, Terraform, Docker,
Kubernetes, Jenkins, Trivy, Prometheus and Grafana.

- [Complete DevOps Project Documentation](devops/README.md)
- [System Architecture](devops/docs/architecture.md)
- [Implementation Screenshots](devops/docs/screenshots/)

The original Online Boutique application was developed by Google.
This portfolio project focuses on DevOps infrastructure and automation.

---
# End-to-End CI/CD Pipeline for Cloud-Native Applications

## Project Overview

A hands-on DevOps and Cloud Engineering project implementing an end-to-end CI/CD pipeline for a distributed microservices-based e-commerce application on AWS.

The project uses Google's open-source Online Boutique application and extends it with custom containerisation, infrastructure automation, continuous integration, continuous delivery, security scanning, Kubernetes orchestration, monitoring and automated failure recovery.

## Technology Stack

| Category | Technologies |
|---|---|
| Cloud Platform | AWS |
| Infrastructure as Code | Terraform |
| Containerisation | Docker, Docker Compose |
| Container Orchestration | Kubernetes, Amazon EKS |
| Container Registry | Amazon ECR |
| CI/CD | Jenkins, GitHub |
| Security | Trivy, AWS IAM, Kubernetes RBAC |
| Monitoring | Prometheus, Grafana |
| Performance Testing | Locust |
| Networking | Amazon VPC, Kubernetes Services |
| Autoscaling | Horizontal Pod Autoscaler, Metrics Server |

## Architecture

```mermaid
flowchart TD
    DEV[Developer] --> GIT[GitHub Repository]
    GIT --> JENKINS[Jenkins CI/CD]
    JENKINS --> BUILD[Docker Image Build]
    BUILD --> SCAN[Trivy Security Scan]
    SCAN --> GATE{Security Gate}
    GATE -->|Fail| STOP[Block Pipeline]
    GATE -->|Pass| TEST[Integration and Load Testing]
    TEST -->|Fail| STOP
    TEST -->|Pass and publish enabled| ECR[Amazon ECR]
    ECR --> EKS[Amazon EKS]
    TF[Terraform] --> VPC[Amazon VPC]
    VPC --> EKS
    EKS --> APP[Online Boutique Microservices]
    EKS --> VERIFY[Rollout Verification]
    VERIFY -->|Failure| ROLLBACK[Automatic Rollback]
    HPA[Horizontal Pod Autoscaler] --> APP
    APP --> PROM[Prometheus]
    PROM --> GRAFANA[Grafana]
```

## Key Implementations

### Containerisation

- Created custom Dockerfiles for 11 application and load-testing components.
- Implemented multi-stage builds and non-root container execution.
- Configured Docker Compose for local orchestration and integration testing.
- Implemented service discovery, environment configuration and Redis storage.
- Reduced container attack surface by removing unnecessary runtime tooling and updating vulnerable packages.

### Infrastructure Automation

- Developed reusable Terraform modules for AWS VPC and EKS infrastructure.
- Provisioned public and private subnets across two availability zones.
- Configured an EKS managed node group with two worker nodes.
- Implemented IAM roles and restricted Kubernetes API endpoint access.
- Used Terraform to manage the infrastructure lifecycle.

### CI/CD Pipeline

The Jenkins pipeline implements:

1. Source code checkout from GitHub.
2. Docker Compose configuration validation.
3. Automated Docker image builds.
4. Trivy vulnerability scanning and security gate.
5. Isolated integration environment deployment.
6. Backend and frontend health checks.
7. Locust performance testing.
8. Optional image publishing to Amazon ECR.
9. Optional deployment to Amazon EKS.
10. Rolling update verification and automatic rollback.
11. Test environment cleanup and artifact archiving.

SCM polling automatically triggers continuous integration when repository changes are detected. Cloud publishing and deployment are controlled through Jenkins build parameters.

### Kubernetes Deployment

- Deployed application microservices using custom Kubernetes manifests.
- Configured ClusterIP services for internal communication.
- Implemented startup, readiness and liveness probes.
- Configured CPU and memory requests and limits.
- Implemented rolling updates and revision-based recovery.
- Configured CPU-based frontend autoscaling using Kubernetes HPA.

### Automated Rollback

The deployment pipeline records the previously deployed image versions before updating Kubernetes workloads.

If a deployment or rollout verification fails, Jenkins attempts to restore the previous image versions and verify workload recovery.

Automatic rollback was tested by intentionally deploying an invalid frontend image tag and confirming restoration of the previous working version.

### Monitoring and Observability

Implemented Prometheus and Grafana using the kube-prometheus-stack Helm chart.

Created a custom infrastructure monitoring dashboard covering:

- Running application pods.
- Available deployment replicas.
- CPU utilisation per pod.
- Memory utilisation per pod.
- Container restart counts.
- Frontend replica count.

The exported Grafana dashboard and Helm configuration are included in the repository.

## DevSecOps and Security

Integrated Trivy into Jenkins to scan all 11 custom Docker images before cloud publishing and deployment.

The security gate blocks CRITICAL vulnerability findings and scanner failures. HIGH findings are reported and archived for investigation.

### Vulnerability Remediation Results

| Service | Before | After |
|---|---:|---:|
| Email | 7 | 1 |
| Recommendation | 7 | 1 |
| Product Catalog | 0 | 0 |
| Payment | 26 | 0 |
| Currency | 26 | 0 |
| Shipping | 0 | 0 |
| Checkout | 0 | 0 |
| Cart | 1 | 0 |
| Ad | 15 | 0 |
| Frontend | 0 | 0 |
| Load Generator | 7 | 1 |
| **Total** | **89** | **3** |

- Reduced reported HIGH and CRITICAL findings by 96.6%.
- Remediated 86 vulnerability findings.
- Zero CRITICAL findings in the verified scans.
- Eight of eleven custom images reported no HIGH or CRITICAL findings.
- Archived individual vulnerability reports through Jenkins.

Three remaining HIGH findings require further investigation and may be associated with inherited SBOM metadata. No vulnerability findings were deliberately suppressed.

## Performance and Integration Testing

Validated product browsing, recommendations, currency conversion, cart operations, simulated checkout and order confirmation.

### Amazon EKS Load Test

| Metric | Result |
|---|---:|
| Concurrent users | 10 |
| Test duration | 2 minutes |
| Total requests | 301 |
| Failed requests | 0 |
| Average response time | 16 ms |
| Median response time | 16 ms |
| 95th percentile | 22 ms |
| 99th percentile | 28 ms |
| Throughput | 2.54 requests/sec |

These results represent a small controlled demonstration workload and are not production capacity benchmarks.

Detailed test evidence is available in [EKS load test results](devops/kubernetes/tests/results/eks-loadtest.txt).

## Repository Structure

```text
online-boutique-devops/
|-- Jenkinsfile
|-- compose.yaml
|-- devops/
|   |-- aws/
|   |   `-- iam/
|   |-- docker/
|   |   `-- Custom Dockerfiles for 11 components
|   |-- jenkins/
|   |   `-- Dockerfile
|   |-- kubernetes/
|   |   |-- Application deployment manifests
|   |   |-- autoscaling/
|   |   |-- monitoring/
|   |   |   `-- dashboards/
|   |   |-- rbac/
|   |   `-- tests/
|   `-- terraform/
|       `-- modules/
|           |-- vpc/
|           `-- eks/
|-- src/
|-- docs/
|-- LICENSE
`-- README.md
```

## Running Locally

Prerequisites:

- Git
- Docker Engine or Docker Desktop
- Docker Compose

Clone the project:

```bash
git clone -b devops-setup https://github.com/Mukkera-madhu/online-boutique-devops.git
cd online-boutique-devops
```

Build and start the application:

```bash
docker compose up -d --build
docker compose ps
```

Access the application:

http://localhost:8081

Run a load test:

```bash
docker compose --profile testing run --rm --no-deps -e USERS=10 -e RATE=1 -e RUN_TIME=2m loadgenerator
```

Stop the application:

```bash
docker compose down
```

## AWS Deployment

Prerequisites include AWS CLI, Terraform, kubectl, Helm, Docker and an authenticated AWS account with appropriate permissions.

Infrastructure configuration is located in `devops/terraform`.

```bash
cd devops/terraform
terraform init
terraform validate
terraform plan
terraform apply
```

Configure the required Kubernetes API access CIDR before planning.

Additional AWS setup is required for ECR repositories, IAM permissions, EKS access entries and Jenkins credentials. Reference IAM policies are provided in `devops/aws/iam`.

The Kubernetes manifests and Jenkinsfile contain environment-specific registry and cluster configuration that must be updated for a different AWS account.

Configure Kubernetes access:

```bash
aws eks update-kubeconfig --region eu-west-1 --name online-boutique-dev-eks
kubectl get nodes
```

After preparing the registry images and updating image references:

```bash
kubectl apply -f devops/kubernetes/namespace.yaml
kubectl apply -f devops/kubernetes/
kubectl get pods -n online-boutique
kubectl port-forward -n online-boutique svc/frontend 8083:8080
```

Access the application at http://localhost:8083.

## Project Evidence

- [Kubernetes load testing](devops/kubernetes/tests/results/)
- [Autoscaling configuration and test logs](devops/kubernetes/autoscaling/)
- [Grafana dashboard](devops/kubernetes/monitoring/dashboards/)
- [Terraform infrastructure](devops/terraform/)
- [Jenkins CI/CD pipeline](Jenkinsfile)
- [Custom Dockerfiles](devops/docker/)
- [IAM policies](devops/aws/iam/)

## Known Limitations

This project is a portfolio demonstration rather than a production-ready platform.

- Terraform uses local state.
- Cloud publishing uses temporary AWS credentials.
- Some AWS access and registry configuration is managed separately from Terraform.
- Worker nodes use public subnets.
- Redis and monitoring storage are not configured for production durability.
- Monitoring focuses on infrastructure metrics rather than application-level service objectives.
- Three HIGH vulnerability findings remain under investigation.
- The security gate successful path and scanner rejection exit code were verified; a full Jenkins security rejection build was not tested.
- Local Docker image tags are shared between CI and local development.
- Cloud resources incur ongoing costs and should be destroyed when testing is complete.

## Future Improvements

- Remote Terraform state management.
- Automated short-lived workload identity.
- Immutable image references throughout the pipeline.
- Private worker nodes and production network architecture.
- Application-level metrics and alerting.
- GitOps-based continuous delivery.

## Author

**Madhu Kiran Mukkera**

DevOps and Cloud Engineering Portfolio Project

GitHub: https://github.com/Mukkera-madhu

## Attribution and License

This project builds upon Google's open-source Online Boutique microservices demo:

https://github.com/GoogleCloudPlatform/microservices-demo

The original application and its contributors are credited for the underlying application implementation.

My contributions focus on containerisation, AWS infrastructure, CI/CD automation, Kubernetes deployment, security, monitoring, testing and failure recovery.

The original documentation is preserved in [docs/UPSTREAM-README.md](docs/UPSTREAM-README.md).

The original Apache 2.0 license is retained in [LICENSE](LICENSE).
