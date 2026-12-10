# Argo CD

This directory contains Argo CD configuration for deploying the microservices application.

## Contents

- `applications/` - Argo CD `Application` manifests:
  - `frontend.yaml` - deploys `helm/helm-frontend`
  - `inventory-service.yaml` - deploys `helm/helm-inventory-service`
  - `order-service.yaml` - deploys `helm/helm-order-service`
  - `product-service.yaml` - deploys `helm/helm-product-service`

Each application is managed in the `argocd` namespace and tracks the `main` branch of this repository. Resources are deployed to the `default` namespace in the local Kubernetes cluster.

All applications use automated synchronization with pruning and self-healing enabled. Changes committed to the referenced Helm charts are therefore reconciled automatically by Argo CD.

## Applying the applications

```sh
kubectl apply -f argocd/applications
```
