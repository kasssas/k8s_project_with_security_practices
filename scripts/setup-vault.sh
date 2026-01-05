#!/bin/bash

# Add HashiCorp Helm Repo
helm repo add hashicorp https://helm.releases.hashicorp.com
helm repo update

# Install Vault
helm install vault hashicorp/vault \
  --namespace vault \
  --create-namespace \
  --set server.dev.enabled=true \
  --set injector.enabled=true

echo "Waiting for Vault pod to be ready..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=vault -n vault --timeout=120s

# Enable KV Secret Engine
kubectl exec -it vault-0 -n vault -- vault secrets enable -path=kv kv-v2

# Put Secrets
# Backend Secrets
kubectl exec -it vault-0 -n vault -- vault kv put kv/backend/postgres \
  POSTGRES_USER=appuser \
  POSTGRES_PASSWORD=apppass

kubectl exec -it vault-0 -n vault -- vault kv put kv/backend/redis \
  REDIS_PASSWORD=redispass \
  REDIS_HOST=redis-0.redis.db-ns.svc.cluster.local

# Database Secrets (Postgres)
kubectl exec -it vault-0 -n vault -- vault kv put kv/db/postgres \
  POSTGRES_USER=appuser \
  POSTGRES_PASSWORD=apppass \
  POSTGRES_DB=appdb

# Database Secrets (Redis)
kubectl exec -it vault-0 -n vault -- vault kv put kv/db/redis \
  REDIS_PASSWORD=redispass

# Write Policies
# Copy policies to container first or write inline. Using heredoc for simplicity via exec.

# Backend Policy
kubectl exec -it vault-0 -n vault -- sh -c 'cat <<EOF | vault policy write backend-policy -
path "kv/data/backend/*" {
  capabilities = ["read"]
}
EOF'

# DB Policy
kubectl exec -it vault-0 -n vault -- sh -c 'cat <<EOF | vault policy write db-policy -
path "kv/data/db/*" {
  capabilities = ["read"]
}
EOF'

# Enable Kubernetes Auth
kubectl exec -it vault-0 -n vault -- vault auth enable kubernetes

# Configure Kubernetes Auth
# Note: In Minikube/Dev mode, we might need adjustments. This assumes standard setup.
K8S_HOST=$(kubectl config view --raw --minify --flatten -o jsonpath='{.clusters[0].cluster.server}')
# Note: This logic for CA CERT extraction might vary based on k8s version.
# For recent K8s, SA tokens are not auto-created as secrets. Vault injects its own.
# We will use the container's token reviewer.

kubectl exec -it vault-0 -n vault -- sh -c '
  vault write auth/kubernetes/config \
    token_reviewer_jwt="$(cat /var/run/secrets/kubernetes.io/serviceaccount/token)" \
    kubernetes_host="https://kubernetes.default.svc" \
    kubernetes_ca_cert="@/var/run/secrets/kubernetes.io/serviceaccount/ca.crt"
'

# Create Roles
# Backend Role
kubectl exec -it vault-0 -n vault -- vault write auth/kubernetes/role/backend-role \
  bound_service_account_names=backend-sa \
  bound_service_account_namespaces=backend-ns \
  policies=backend-policy \
  ttl=1h

# DB Role
kubectl exec -it vault-0 -n vault -- vault write auth/kubernetes/role/db-role \
  bound_service_account_names=db-sa \
  bound_service_account_namespaces=db-ns \
  policies=db-policy \
  ttl=1h

echo "Vault Setup Complete!"
