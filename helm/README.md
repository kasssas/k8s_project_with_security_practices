# Helm Charts

This directory contains Helm charts for the application.

## Charts
- **devops-app**: Unified chart deploying all components (Frontend, Backend, DB + Security/HPA configs).
- **frontend**: Standalone frontend chart.
- **backend**: Standalone backend chart.
- **db**: Standalone database chart.

## Configuration
All charts support:
- **Vault Integration**: ENABLED by default in `values.yaml`.
- **HPA**: Enabled for frontend/backend.
- **ResourceQuota**: Configured for all namespaces.
- **Image Credentials**: Configurable via values.

## Installation
```bash
helm install my-app helm/devops-app
```
