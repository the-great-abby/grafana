#!/bin/bash

# Grafana Setup Script for Docker Desktop
# This script automates the initial setup process

set -e

echo "🚀 Setting up Grafana on Docker Desktop Kubernetes..."
echo ""

# Check prerequisites
echo "=== Checking Prerequisites ==="
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl not found. Please install kubectl first."
    exit 1
fi

if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Cannot connect to Kubernetes cluster. Make sure:"
    echo "   1. Docker Desktop is running"
    echo "   2. Kubernetes is enabled in Docker Desktop"
    echo "   3. kubectl is configured for Docker Desktop"
    exit 1
fi

echo "✅ kubectl is available and can connect to cluster"
echo ""

# Create storage directories
echo "=== Setting up Storage ==="
echo "Creating storage directories..."
mkdir -p /tmp/grafana-data /tmp/grafana-plugins
echo "✅ Storage directories created"
echo ""

# Deploy Grafana
echo "=== Deploying Grafana ==="
echo "Creating namespace and deploying resources..."
make deploy
echo "✅ Grafana deployment initiated"
echo ""

# Wait for deployment
echo "=== Waiting for Deployment ==="
echo "Waiting for Grafana pod to be ready..."
kubectl wait --for=condition=ready pod -l app=grafana -n grafana --timeout=300s
echo "✅ Grafana pod is ready"
echo ""

# Show status
echo "=== Deployment Status ==="
make status
echo ""

# Discover Prometheus
echo "=== Discovering Prometheus Services ==="
make discover-prometheus
echo ""

echo "🎉 Setup Complete!"
echo ""
echo "Next Steps:"
echo "1. Update the Prometheus data source URL in k8s/datasources.yaml"
echo "2. Redeploy the data source: kubectl apply -f k8s/datasources.yaml -n grafana"
echo "3. Access Grafana: make port-forward"
echo "4. Login with admin/admin"
echo ""
echo "For troubleshooting, see DOCKER-DESKTOP.md"
