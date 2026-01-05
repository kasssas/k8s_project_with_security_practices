#!/bin/bash

# Install Kyverno
kubectl create -f https://github.com/kyverno/kyverno/releases/latest/download/install.yaml

# Wait for Kyverno to be ready
echo "Waiting for Kyverno to be ready..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=kyverno -n kyverno --timeout=120s

# Apply Cluster Policy
# Note: You must update the public key in d:/Project/k8s/kyverno/cluster-policy.yaml first!
kubectl apply -f ../k8s/kyverno/cluster-policy.yaml

echo "Kyverno Setup Complete."
