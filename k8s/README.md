# Kubernetes Manifests

This directory contains raw Kubernetes manifests for the application components.

## Structure
- **frontend/**: Deployment, Service, HPA, ResourceQuota, Vault Annotations.
- **backend/**: Deployment, Service, SA, HPA, ResourceQuota, Vault Annotations.
- **db/**: StatefulSets (Postgres/Redis), Services, SA, ResourceQuota, Vault Annotations.
- **kyverno/**: ClusterPolicy for image verification.

## How to Apply
```bash
# Create Namespaces
kubectl create ns frontend-ns backend-ns db-ns

# Apply Database
kubectl apply -f k8s/db/

# Apply Backend
kubectl apply -f k8s/backend/

# Apply Frontend
kubectl apply -f k8s/frontend/
```
**Note**: Ensure Vault and Kyverno are set up before applying manifests, as pods rely on Vault Agent Injection and signed images.
