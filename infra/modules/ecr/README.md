# Elastic Container Registry module

This module creates an Amazon Elastic Container Registry (ECR) repository for storing the application's Docker images. Image tags are immutable, preventing an existing version from being overwritten accidentally. Each newly pushed image is automatically scanned for vulnerabilities and encrypted at rest with AES-256 encryption.

It also applies a lifecycle policy to keep the repository tidy and control storage costs. Untagged images are removed after the configured retention period, while only the configured number of most recent image revisions is retained. By default, Terraform cannot delete a repository that still contains images, which helps avoid unintended loss of container artifacts. The module exposes the repository details needed by CI/CD workflows to build, push, and deploy application images.

