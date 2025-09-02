deploy - Use `make deploy` once cluster is healthy
Access - Use `make port-forward` to access on port 14000


# Grafana Kubernetes Deployment

A single, stable Grafana instance deployed in Kubernetes to provide centralized dashboard access to Prometheus metrics from other cluster systems.

## Project Overview

This project establishes a Grafana server in Kubernetes with the following characteristics:
- **Single instance** for stability and resource efficiency
- **Persistent storage** for dashboards and configurations
- **Prometheus integration** as the primary data source
- **Resource-constrained design** with 1 replica maximum
- **Namespace isolation** in the `grafana` namespace
- **Docker Desktop optimized** for local development

## Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Grafana Pod  │    │  Persistent     │    │   Prometheus    │
│   (1 replica)  │◄──►│     Storage     │    │   Data Source   │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │
         ▼
┌─────────────────┐
│  Grafana UI     │
│  Port: 14000+   │
└─────────────────┘
```

## Prerequisites

- **Docker Desktop** with Kubernetes enabled
- **kubectl** configured for Docker Desktop cluster access
- **Port range 14000-14500** available on your host
- **Prometheus services** running in your cluster (to be discovered)

## Quick Start

### Option 1: Automated Setup (Recommended)
```bash
# Run the automated setup script
./scripts/setup.sh
```

### Option 2: Manual Setup

### Option 3: Ollama Dashboard Setup
```bash
# Deploy Grafana with Ollama dashboard
make deploy
make deploy-ollama-dashboard
make restart-grafana
make port-forward

# Access Grafana at http://localhost:14000
# Username: admin, Password: admin
# The Ollama System Dashboard will be automatically available
```

### Option 4: All Services Dashboard Setup
```bash
# Deploy Grafana with all discovered service dashboards
make deploy
make deploy-all-services
make restart-grafana
make port-forward

# Access Grafana at http://localhost:14000
# Username: admin, Password: admin
# All dashboards will be automatically available:
# - Ollama System Dashboard
# - Trading System Dashboard
# - PostgreSQL Database Dashboard
# - Infrastructure Metrics Collector
# - Metrics Test Service
```

#### 1. Create Namespace and Deploy
```bash
# Deploy using kubectl manifests
make deploy

# Or using Helm
make deploy-helm
```

#### 2. Discover Prometheus Services
```bash
# Find Prometheus services in your cluster
make discover-prometheus
```

#### 3. Update Data Source Configuration
Edit `k8s/datasources.yaml` with the discovered Prometheus endpoints, then:
```bash
kubectl apply -f k8s/datasources.yaml -n grafana
```

#### 4. Access Grafana
```bash
# Port forward for local access
make port-forward

# Then visit http://localhost:14000
# Username: admin, Password: admin
```

## Docker Desktop Specific Features

- **Local Storage**: Uses `hostPath` storage in `/tmp/` directories
- **Port Forwarding**: Automatic port forwarding to localhost
- **Resource Optimization**: Conservative resource limits for local development
- **Easy Discovery**: Built-in Prometheus service discovery

## Configuration

### Data Sources
- **Prometheus**: Primary data source for metrics
- **Ollama-Prometheus**: Dedicated data source for Ollama metrics at `prometheus.ollama-controller.svc.cluster.local:9090`
- **Trading-System-Prometheus**: Trading system metrics at `prometheus.trading-system.svc.cluster.local:11190`
- **Infrastructure-Metrics-Collector**: Infrastructure metrics at `infrastructure-metrics-collector.trading-system.svc.cluster.local:11103`
- **Metrics-Test-Service**: Test service metrics at `metrics-test-service.trading-system.svc.cluster.local:11100`
- **Postgres-Monitoring**: PostgreSQL database metrics at `postgres-monitoring.postgres-infra.svc.cluster.local:9090`
- Configuration stored in persistent volume
- Service discovery for Prometheus endpoints

### Dashboards
- **Ollama System Dashboard**: Comprehensive monitoring dashboard for Ollama LLM service
  - Request rate and response times
  - Memory and disk usage
  - Error rates and success metrics
  - Token generation rates
  - Active connections and models loaded
  - 95th percentile and median response times

- **Trading System Dashboard**: Monitoring for trading system services
  - HTTP request rates and response times
  - Memory and CPU usage
  - Error rates and service health
  - Process metrics and performance indicators

- **PostgreSQL Database Dashboard**: Database monitoring and performance
  - Transaction commits and rollbacks
  - Database size and active connections
  - Longest transaction duration
  - Block reads and database performance metrics

### Storage
- **Dashboards**: 5Gi persistent volume (`/tmp/grafana-data`)
- **Configurations**: Persistent volume storage
- **Plugins**: 1Gi persistent volume (`/tmp/grafana-plugins`)

### Security
- Basic authentication (admin/admin)
- No anonymous access
- CORS policies configured
- Future: OAuth integration planned

## Port Configuration

| Service | Internal Port | External Port | Purpose |
|---------|---------------|---------------|---------|
| Grafana | 3000 | 14000 | Web UI access |
| Metrics | 9090 | 14001 | Prometheus metrics |

## Resource Requirements

### Minimum (Docker Desktop)
- **CPU**: 250m request, 500m limit
- **Memory**: 256Mi request, 512Mi limit
- **Storage**: 5Gi persistent volume

### Recommended Docker Desktop Settings
- **Memory**: 8GB+ allocation
- **CPU**: 4+ cores allocation
- **Disk**: SSD preferred

## Management Commands

```bash
# Check deployment status
make status

# View logs
make logs

# Check storage
make storage

# Test connectivity
make test

# Discover Prometheus services
make discover-prometheus

# Clean up
make clean
```

## Troubleshooting

### Common Docker Desktop Issues
1. **Port Already in Use**: Check with `lsof -i :14000`
2. **Storage Issues**: Verify `/tmp/grafana-*` directories exist
3. **Resource Constraints**: Increase Docker Desktop memory/CPU allocation
4. **Pod Stuck in Pending**: Check storage and resource availability

### Debug Commands
```bash
# Check pod status
kubectl get pods -n grafana

# Check logs
kubectl logs -n grafana deployment/grafana

# Check storage
kubectl get pvc -n grafana
kubectl get pv

# Check services
kubectl get svc -n grafana
```

## Development

### Local Testing
- Use virtual environments for dependencies
- Test manifests locally before deployment
- Validate configuration changes

### Deployment Process
- Use kubectl manifests for Docker Desktop
- Implement proper versioning
- Test configuration changes

## Ollama Dashboard Features

The Ollama System Dashboard provides comprehensive monitoring for your Ollama LLM service with the following metrics:

### Performance Metrics
- **Request Rate**: Requests per second over time
- **Response Times**: 95th percentile and median response times
- **Error Rate**: Percentage of failed requests (4xx/5xx errors)
- **Success Rate**: Percentage of successful requests (2xx responses)

### Resource Usage
- **Memory Usage**: Current memory consumption in bytes
- **Disk Usage**: Storage usage for models and data
- **Active Connections**: Number of concurrent connections

### LLM-Specific Metrics
- **Token Generation Rate**: Tokens generated per second
- **Models Loaded**: Number of currently loaded models

### Dashboard Features
- **Auto-refresh**: Updates every 30 seconds
- **Time Range**: Default 1-hour view, adjustable
- **Dark Theme**: Optimized for monitoring environments
- **Responsive Layout**: 2x5 grid layout for optimal viewing

## Future Roadmap

- [ ] Additional data sources (Loki, Tempo)
- [ ] OAuth authentication setup
- [ ] Alerting system with Discord
- [ ] External access configuration
- [ ] Advanced dashboard templates
- [ ] Backup and restore automation
- [ ] Custom Ollama model-specific dashboards
- [ ] Alerting rules for Ollama performance thresholds

## Contributing

1. Follow the established rules in `.cursor/rules/`
2. Test changes locally before deployment
3. Update documentation for configuration changes
4. Use proper versioning and rollback procedures

## Documentation

- **[Docker Desktop Guide](DOCKER-DESKTOP.md)** - Docker Desktop specific setup and troubleshooting
- **[Deployment Guide](DEPLOYMENT.md)** - Comprehensive deployment instructions
- **[Helm Values](helm-values.yaml)** - Custom Helm configuration

## License

[Add your license here]
