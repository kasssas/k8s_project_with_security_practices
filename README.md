# Secure DevOps Kubernetes Project

## Overview
This project is a comprehensive microservices application deployed on Kubernetes, demonstrating advanced DevOps practices including **Horizontal Pod Autoscaling (HPA)**, **Resource Quotas**, **Secret Management with HashiCorp Vault**, **Image Signing/Verification with Cosign & Kyverno**, and **Network Policies**.

The application consists of:
- **Frontend**: A React-based UI served via Nginx.
- **Backend**: A Python Flask API.
- **Database**: PostgreSQL (Primary Data) and Redis (Caching).

## Technologies
- **Kubernetes**: Container Orchestration.
- **Helm**: Package Management.
- **HashiCorp Vault**: Secret Management.
- **Cosign / Kyverno**: Supply Chain Security (Image Signing/Policy).
- **Ingress Nginx**: Traffic Management.
- **Docker**: Containerization.

## Architecture

![Architecture Diagram](assets/architecture.png)

## Security Implementation

### 1. Secret Management (Vault)
Kubernetes Secrets are replaced by HashiCorp Vault.
- **Auth Method**: Kubernetes Auth (ServiceAccount mappings).
- **Injection**: Vault Agent Injector writes secrets to `/vault/secrets/` inside pods.
- **Policies**: Fine-grained policies for `backend-ns` and `db-ns`.

### 2. Supply Chain Security (Cosign & Kyverno)
- **Signing**: Images are signed using `cosign` and a private key.
- **Verification**: Kyverno `ClusterPolicy` ensures only images signed with the trusted public key are allowed to run.

### 3. Network Policies
- Traffic is restricted between namespaces. Backend can access DB; Frontend can access Backend (via Ingress/Service).

### 4. Resource Management
- **HPA**: Autoscaling based on CPU utilization (50% target).
- **ResourceQuotas**: Limits on CPU/Memory per namespace.

## deployment Guide

### Prerequisites
- Kubernetes Cluster .
- Helm installed.
- Vault installed.
- Kyverno installed.

### Step 1: Install Security Components
```bash
# Install Vault & Configure Secrets
./scripts/setup-vault.sh

# Install Kyverno & Apply Policies
./scripts/setup-kyverno.sh
```

### Step 2: Deploy Application (Helm)
You can deploy using the unified chart or separate charts.

**Unified Chart:**
```bash
helm install devops-app helm/devops-app -n default --create-namespace
```

**Verify Pods:**
```bash
kubectl get pods -A
```

## Accessing the Application

To access the frontend in your browser, follow these steps:

### 1. Update Hosts File
Since the application uses a custom domain `frontend.nti.com`, you need to map it to your Kubernetes cluster's IP (e.g., Minikube IP or Localhost).

**Windows (as Administrator):**
Add the following to `C:\Windows\System32\drivers\etc\hosts`:
```bash
<MINIKUBE_IP> frontend.nti.com
```

**Linux / macOS:**
Add the following to `/etc/hosts`:
```bash
<MINIKUBE_IP> frontend.nti.com
```

### 2. Open in Browser
Once the hosts file is updated, you can access the app at:
[https://frontend.nti.com](https://frontend.nti.com)

### 3. Application UI
Here is a preview of the application once accessed:

![Application UI](assets/Screenshot%202026-01-03%20212914.png)

### Step 3: Verify Security
**Check Vault Injection:**
```bash
kubectl exec -it -n backend-ns deploy/backend -- cat /vault/secrets/config
```
**Check Signed Images:**
Kyverno will block unsigned images matching the policy rules.

## Directory Structure
- `k8s/`: Raw Kubernetes Manifests.
- `helm/`: Helm Charts.
- `scripts/`: Setup scripts.
- `vault/`: Vault Policies.

