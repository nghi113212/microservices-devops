# Shared infrastructure

This directory provisions the infrastructure shared by every deployment environment. It creates the common VPC, public and private subnets, and the central ECR repository that stores application container images.

It also configures GitHub Actions deployment roles through OIDC and creates the SSM parameter used to store the image digest approved in staging for promotion to production. The outputs from this stack are consumed as remote Terraform state by the staging and production stacks.
