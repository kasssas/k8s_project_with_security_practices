#!/bin/bash

# Image Signing Helper Script
# Usage: ./sign-images.sh <image_tag> [frontend|backend|all]

TAG=$1
COMPONENT=$2

if [ -z "$TAG" ]; then
  echo "Usage: ./sign-images.sh <image_tag> [frontend|backend|all]"
  exit 1
fi

# Check for Cosign Key
if [ ! -f "cosign.key" ]; then
  echo "Cosign private key (cosign.key) not found."
  echo "Generating new key pair..."
  # Prompt for password (optional) usually cosign asks interactively.
  # For automation, we might want a passwordless key or one from env. 
  # Here we let cosign handle interactivity.
  cosign generate-key-pair
  
  echo "----------------------------------------------------------------"
  echo "IMPORTANT: Key pair generated."
  echo "You MUST update 'k8s/kyverno/cluster-policy.yaml' with the content of 'cosign.pub'."
  echo "----------------------------------------------------------------"
  read -p "Press Enter to continue after you have updated the ClusterPolicy (or Ctrl+C to stop)..."
fi

sign_frontend() {
  FULL_IMAGE="docker.io/mostafakassas55/kubernetes:frontend$TAG"
  echo "Signing Frontend Image: $FULL_IMAGE"
  cosign sign --key cosign.key -y "$FULL_IMAGE"
}

sign_backend() {
  FULL_IMAGE="docker.io/mostafakassas55/kubernetes:backend$TAG"
  echo "Signing Backend Image: $FULL_IMAGE"
  cosign sign --key cosign.key -y "$FULL_IMAGE"
}

if [ "$COMPONENT" == "frontend" ]; then
  sign_frontend
elif [ "$COMPONENT" == "backend" ]; then
  sign_backend
else
  sign_frontend
  sign_backend
fi

echo "----------------------------------------------------------------"
echo "Images have been signed."
echo "Ensure you have applied the updated ClusterPolicy:"
echo "  kubectl apply -f k8s/kyverno/cluster-policy.yaml"
echo "----------------------------------------------------------------"
