# Microservices DevOps 

## 1. Solution Overview

This project focuses on the DevOps lifecycle for a containerized microservices application: automated quality and security checks, immutable image delivery, digest-based promotion, and AWS infrastructure managed with Terraform. The application consists of a frontend and three backend services; its product and order events provide a realistic workload for deployment and monitoring.

## 2. What Was Implemented

| Area | Implementation |
| --- | --- |
| Container | Multi-stage build, separate Docker images for the frontend and backend services, built and scanned in CI. |
| Continuous integration | Component-specific GitHub Actions workflows run tests, linting, dependency audits, Dockerfile linting, secret scans, and image vulnerability scans (Trivy). |
| Supply chain security | ECR image tags are immutable; deployments use verified image digests; CI produces SPDX JSON SBOM artifacts. |
| AWS identity and access | GitHub Actions authenticates through OIDC and assumes separate, scoped staging and production deployment roles. |
| Infrastructure as code | Terraform manages networking, ECR, SSM, IAM, ALB, ECS Fargate, MSK, and CloudWatch resources. Using an S3 remote backend for state. |
| Environment promotion | Staging builds changed components and records approved digests; production deploys selected staging-approved digests. |
| Deployment reliability | ECS CPU target tracking, ALB health checks, and workflow waits for ECS service stability. |
| Monitoring | ECS Container Insights, production CloudWatch dashboard, and alarms for CPU, unhealthy targets, and ALB 5xx errors. |

The table summarizes the project's DevOps capabilities. The application is described only where it explains how builds, deployments, and operational monitoring work.

## 3. Architecture

- ### AWS
![alt text](<imgs/AWS Architecture microservice-devops.png>)

The AWS environment is split into shared infrastructure and two independent application environments (`staging` and `production`). The shared Terraform stack provides the VPC, public and private subnets, ECR repository, GitHub Actions OIDC roles, and an SSM parameter for approved image digests. `Staging` and `production` use the shared network but **each has its own ALB, ECS Fargate services, security groups, and Amazon MSK cluster.**

*Some facts:*

Terraform state is stored remotely in S3, with a separate state key for each stack.

Fargate tasks use public subnets and public IPs to avoid NAT Gateway cost.

CloudWatch is always enabled for production environment, while this feature is turned off by default in staging environment.

Number of task or type of MSK instance is different in each environment.

- ### Application
```mermaid
flowchart LR
    Browser[User browser] --> ALB[Public Application Load Balancer]
    ALB --> Frontend[Frontend container on ECS Fargate]
    ALB --> Product[Product service on ECS Fargate]
    ALB --> Order[Order service on ECS Fargate]
    ALB --> Inventory[Inventory service on ECS Fargate]
    Frontend -->|HTTP API requests| ALB
    Product --> ProductDB[(MongoDB)]
    Order --> OrderDB[(MongoDB)]
    Inventory --> InventoryDB[(MongoDB)]
    Product -->|products.created| MSK[(Amazon MSK)]
    Order -->|orders.created| MSK
    MSK -->|product and order events| Inventory
    MSK -->|inventory result| Order
```

The ALB is internet facing and listens for HTTP traffic. It forwards the default route to the frontend and uses path rules to route API requests to the corresponding backend target group. API path prefixes are rewritten before forwarding, so the services receive their normal API paths. Target groups use each service's `/api/health` endpoint for health checks.

ECS services run as Fargate tasks with `awsvpc` networking. In the current Terraform configuration, tasks use public subnets with public IP assignment. Security groups restrict inbound task traffic to the ALB, and permit ECS tasks to connect to MSK using the IAM authentication port. MSK brokers are placed in private subnets and require SASL/IAM client authentication. The application code uses MongoDB connection URIs for persistence; the database itself is not provisioned by these Terraform stacks.

## 4. CI/CD

```shell
Component change on feat/** or PR to staging/main
  -> install locked dependencies
  -> tests, lint
  -> dependency audit
  -> Hadolint and secret scan
  -> Docker build and Trivy image scan
  -> upload coverage report and SPDX SBOM

Push to staging branch
  -> detect changed components
  -> authenticate to AWS with staging OIDC role
  -> build images with commit-SHA tags
  -> push images to ECR and capture immutable digests
  -> save approved digests in SSM
  -> deploy selected digests to staging ECS
  -> wait for service stability

Manual production deployment (select service or all)
  -> authenticate to AWS with production OIDC role
  -> read staging-approved digest from SSM
  -> verify digest format and image exists in ECR
  -> deploy the same digest to production ECS
  -> wait for service stability
```

## 5. Security

Security controls are applied throughout the delivery lifecycle:

- **Source:** Component tests, frontend linting, npm audit, and Trivy secret scanning check changes before deployment.
- **Build:** Hadolint checks Dockerfiles, while Trivy scans built images for HIGH and CRITICAL vulnerabilities. ECR scans images on push.
- **Supply chain:** Immutable SHA tag, SPDX JSON SBOM artifacts, and digest-based deployments.
- **Identity:** GitHub Actions uses OIDC to obtain temporary AWS credentials through separate, least-privilege staging and production IAM roles.
- **Permissions:** Staging can push images and update approved digests. Production can read approved digests and deploy ECS services, but cannot change the approval parameter. ECS task roles grant MSK access only to services that require it.
- **Network:** Security groups allow HTTP ingress to the ALB, ALB-to-ECS traffic on configured application ports, and ECS-to-MSK traffic on the IAM authentication port.
- **Deployment:** Manual production approval.

## 6. Monitoring and Reliability

ECS Container Insights is enabled on each cluster. In production, CloudWatch alarms watch for service CPU utilization above 80% for five consecutive one minute periods, at least one unhealthy ALB target, and ALB generated HTTP 5xx errors. The production CloudWatch dashboard displays ECS CPU and memory utilization, desired and running task counts, ALB request count, target response time, 5xx errors, and healthy and unhealthy target counts.

The monitoring module supports the same alarms and dashboard for staging, but the current staging configuration leaves them disabled. ALB health checks use the application health endpoints to determine whether tasks can receive traffic.

## 7. Infrastructure Deployment Order

Provision Terraform stacks in this order:

1. `infra/bootstrap` creates the remote state S3 bucket. Its initial state is local and should be stored safely.
2. `infra/lived/shared` creates shared networking, ECR, deployment identity, and the approved image digest parameter.
3. `infra/lived/staging` creates the staging application environment.
4. `infra/lived/production` creates the production application environment.

Each stack contains example variable and backend configuration files. Configure AWS credentials, state bucket details, account specific values, service images, and application connection URIs for the target account before applying Terraform. Consult the README in each stack and module for its specific responsibilities.
