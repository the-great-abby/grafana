#!/bin/bash

# Prometheus Service Discovery Script
# This script helps discover Prometheus services in your cluster

echo "🔍 Discovering Prometheus services in your cluster..."
echo ""

# Check for Prometheus services across all namespaces
echo "=== Prometheus Services ==="
kubectl get svc --all-namespaces | grep -i prometheus || echo "No Prometheus services found"

echo ""
echo "=== Prometheus Endpoints ==="
kubectl get endpoints --all-namespaces | grep -i prometheus || echo "No Prometheus endpoints found"

echo ""
echo "=== Prometheus Pods ==="
kubectl get pods --all-namespaces | grep -i prometheus || echo "No Prometheus pods found"

echo ""
echo "=== All Services (looking for metrics-related) ==="
kubectl get svc --all-namespaces | grep -E "(metrics|monitoring|prometheus)" || echo "No metrics-related services found"

echo ""
echo "=== Cluster IPs and Ports ==="
echo "If you found Prometheus services above, note their:"
echo "- Namespace"
echo "- Service name"
echo "- Port number"
echo ""
echo "Then update k8s/datasources.yaml with the correct URL format:"
echo "http://<service-name>.<namespace>.svc.cluster.local:<port>"
echo ""
echo "Example: http://prometheus.monitoring.svc.cluster.local:9090"
echo "Or just: http://prometheus:9090 (if in same namespace)"
