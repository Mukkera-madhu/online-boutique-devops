# Online Boutique — DevOps Architecture

```mermaid
flowchart TD
    DEV[Developer] --> GIT[GitHub Repository]
    GIT -->|SCM Polling| JENKINS[Jenkins CI/CD]

    subgraph CI[Continuous Integration]
        JENKINS --> BUILD[Docker Image Build]
        BUILD --> TRIVY[Trivy Security Scan]
        TRIVY --> COMPOSE[Docker Compose Test Environment]
        COMPOSE --> HEALTH[Integration Health Checks]
        HEALTH --> LOCUST[Locust Load Testing]
    end

    LOCUST -->|Tests Passed and Publishing Enabled| ECR[Amazon ECR]

    subgraph AWS[AWS Cloud - eu-west-1]
        TF[Terraform] --> VPC

        subgraph VPC[Multi-AZ VPC]
            EKS[Amazon EKS Control Plane]

            subgraph WORKERS[Managed Worker Nodes - Two AZs]
                APP[10 Application Microservices]
                REDIS[Redis Cart Database]
                HPA[Horizontal Pod Autoscaler]
                PROM[Prometheus]
                GRAF[Grafana]

                APP --> REDIS
                HPA -->|Scales Frontend| APP
                APP -.->|Infrastructure Metrics| PROM
                PROM --> GRAF
            end

            EKS --> WORKERS
        end
    end

    ECR -->|Container Images| APP
    JENKINS -->|Rolling Deployment| EKS
    EKS -->|Rollout Failure| ROLLBACK[Automatic Rollback]
    ROLLBACK -->|Restore Previous Images| EKS
    USER[Application User] -->|Port Forwarding| APP
```

## Architecture Highlights

- Automated CI/CD using Jenkins and GitHub.
- Containerised microservices using Docker.
- Automated vulnerability scanning using Trivy.
- Infrastructure provisioning using Terraform.
- Container image publishing to Amazon ECR.
- Kubernetes orchestration using Amazon EKS.
- Rolling deployments and tested automatic rollback.
- CPU-based frontend HPA configuration.
- Infrastructure monitoring using Prometheus and Grafana.
- Integration and performance testing using Locust.

## Deployment Status

The AWS environment was provisioned, deployed, tested and subsequently
destroyed to avoid ongoing cloud costs. Implementation evidence is
available in the screenshots directory.

HPA configuration was validated; actual scale-up remains unverified.
