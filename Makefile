# Grafana Kubernetes Deployment Makefile

.PHONY: help deploy deploy-helm deploy-manifests delete port-forward logs status clean discover-prometheus

# Default target
help:
	@echo "Grafana Kubernetes Deployment"
	@echo ""
	@echo "Available targets:"
	@echo "  deploy          - Deploy Grafana using kubectl manifests"
	@echo "  deploy-all      - Deploy Grafana + Ollama dashboard (complete setup)"
	@echo "  deploy-all-services - Deploy Grafana + all discovered service dashboards"
	@echo "  deploy-ollama-dashboard - Deploy Ollama dashboard components"
	@echo "  restart-grafana - Restart Grafana to load new configuration"
	@echo "  deploy-helm     - Deploy Grafana using Helm chart"
	@echo "  delete          - Delete Grafana deployment"
	@echo "  port-forward    - Port forward Grafana service to localhost:14000"
	@echo "  logs            - Show Grafana pod logs"
	@echo "  status          - Show deployment status"
	@echo "  clean           - Clean up all resources"
	@echo "  namespace       - Create grafana namespace"
	@echo "  storage         - Check storage status"
	@echo "  test            - Test Grafana connectivity"
	@echo "  discover-prometheus - Discover Prometheus services in cluster"

# Create namespace
namespace:
	kubectl create namespace grafana --dry-run=client -o yaml | kubectl apply -f -

# Deploy using kubectl manifests
deploy: namespace
	kubectl apply -f k8s/ -n grafana
	@echo "Grafana deployed. Use 'make port-forward' to access."

# Deploy everything including Ollama dashboard
deploy-all: deploy deploy-ollama-dashboard restart-grafana
	@echo "Complete Grafana deployment with Ollama dashboard ready."
	@echo "Access at: http://localhost:14000 (admin/admin)"

# Deploy Ollama dashboard components
deploy-ollama-dashboard: namespace
	kubectl apply -f k8s/datasources.yaml -n grafana
	kubectl apply -f k8s/dashboards.yaml -n grafana
	kubectl apply -f k8s/dashboard-provider.yaml -n grafana
	@echo "Ollama dashboard components deployed."
	@echo "Restart Grafana pod to load new configuration: kubectl rollout restart deployment/grafana -n grafana"

# Deploy all discovered services dashboards
deploy-all-services: namespace
	kubectl apply -f k8s/datasources.yaml -n grafana
	kubectl apply -f k8s/dashboards.yaml -n grafana
	kubectl apply -f k8s/dashboard-provider.yaml -n grafana
	@echo "All service dashboards deployed:"
	@echo "  - Ollama System Dashboard"
	@echo "  - Trading System Dashboard"
	@echo "  - PostgreSQL Database Dashboard"
	@echo "  - Infrastructure Metrics Collector"
	@echo "  - Metrics Test Service"
	@echo "Restart Grafana pod to load new configuration: kubectl rollout restart deployment/grafana -n grafana"

# Restart Grafana to load new configuration
restart-grafana:
	kubectl rollout restart deployment/grafana -n grafana
	@echo "Grafana pod restarting. Check status with: make status"

# Deploy using Helm
deploy-helm: namespace
	helm repo add grafana https://grafana.github.io/helm-charts
	helm repo update
	helm install grafana grafana/grafana \
		--namespace grafana \
		--set replicaCount=1 \
		--set persistence.enabled=true \
		--set persistence.size=5Gi \
		--set service.type=ClusterIP \
		--set service.port=3000 \
		--set adminPassword=admin \
		--set datasources."datasources\.yaml".apiVersion=1 \
		--set datasources."datasources\.yaml".datasources[0].name=Prometheus \
		--set datasources."datasources\.yaml".datasources[0].type=prometheus \
		--set datasources."datasources\.yaml".datasources[0].url=http://prometheus:9090 \
		--set datasources."datasources\.yaml".datasources[0].isDefault=true

# Delete deployment
delete:
	kubectl delete -f k8s/ -n grafana || true
	kubectl delete namespace grafana || true

# Port forward for local access (using requested port 14000)
port-forward:
	@echo "Port forwarding Grafana to localhost:14000..."
	@echo "Access Grafana at: http://localhost:14000"
	@echo "Username: admin, Password: admin"
	kubectl port-forward -n grafana svc/grafana 14000:3000

# Show logs
logs:
	kubectl logs -n grafana deployment/grafana -f

# Show deployment status
status:
	@echo "=== Grafana Deployment Status ==="
	kubectl get pods -n grafana
	@echo ""
	@echo "=== Services ==="
	kubectl get svc -n grafana
	@echo ""
	@echo "=== Storage ==="
	kubectl get pvc -n grafana
	@echo ""
	@echo "=== ConfigMaps ==="
	kubectl get configmap -n grafana

# Check storage status
storage:
	@echo "=== Storage Status ==="
	kubectl get pvc -n grafana
	@echo ""
	@echo "=== Storage Classes ==="
	kubectl get storageclass
	@echo ""
	@echo "=== Persistent Volumes ==="
	kubectl get pv

# Test connectivity
test:
	@echo "Testing Grafana connectivity..."
	kubectl run test-grafana --rm -i --restart=Never --image=curlimages/curl -- \
		curl -s -o /dev/null -w "%{http_code}" http://grafana:3000/api/health || echo "Connection failed"

# Discover Prometheus services
discover-prometheus:
	@echo "🔍 Discovering Prometheus services in your cluster..."
	@echo ""
	@echo "=== Prometheus Services ==="
	kubectl get svc --all-namespaces | grep -i prometheus || echo "No Prometheus services found"
	@echo ""
	@echo "=== Prometheus Endpoints ==="
	kubectl get endpoints --all-namespaces | grep -i prometheus || echo "No Prometheus endpoints found"
	@echo ""
	@echo "=== Prometheus Pods ==="
	kubectl get pods --all-namespaces | grep -i prometheus || echo "No Prometheus pods found"
	@echo ""
	@echo "=== All Services (looking for metrics-related) ==="
	kubectl get svc --all-namespaces | grep -E "(metrics|monitoring|prometheus)" || echo "No metrics-related services found"
	@echo ""
	@echo "=== Next Steps ==="
	@echo "1. Note the service names, namespaces, and ports from above"
	@echo "2. Update k8s/datasources.yaml with the correct URL"
	@echo "3. Redeploy: kubectl apply -f k8s/datasources.yaml -n grafana"

# Clean up all resources
clean: delete
	@echo "Cleaning up..."
	kubectl delete pvc --all -n grafana || true
	kubectl delete pv grafana-storage-pv grafana-plugins-pv || true
	@echo "Cleanup complete"

# Show resource usage
resources:
	@echo "=== Resource Usage ==="
	kubectl top pods -n grafana || echo "Metrics server not available"
	@echo ""
	@echo "=== Resource Limits ==="
	kubectl describe resourcequota -n grafana

# Backup dashboards (future enhancement)
backup:
	@echo "Backup functionality not yet implemented"
	@echo "Future: Export dashboards and configurations"

# Restore dashboards (future enhancement)
restore:
	@echo "Restore functionality not yet implemented"
	@echo "Future: Import dashboards and configurations"
