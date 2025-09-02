# Docker Desktop Deployment Guide

## Docker Desktop Specific Setup

This guide is tailored for running Grafana on Docker Desktop's Kubernetes cluster.

## Prerequisites

1. **Docker Desktop**: Latest version with Kubernetes enabled
2. **kubectl**: Configured to access Docker Desktop cluster
3. **Ports**: Ensure ports 14000-14500 are available on your host

## Docker Desktop Considerations

### Storage
- Uses `hostPath` storage with `/tmp/` directories
- Data persists across pod restarts but not across host reboots
- For production-like persistence, consider moving data to a permanent location

### Port Forwarding
- Docker Desktop handles port forwarding automatically
- NodePort services work within the cluster
- External access via `localhost:14000`

### Resource Limits
- Docker Desktop has limited resources by default
- Grafana is configured with conservative limits
- Adjust Docker Desktop resource allocation if needed

## Quick Start

### 1. Enable Kubernetes in Docker Desktop
1. Open Docker Desktop
2. Go to Settings → Kubernetes
3. Check "Enable Kubernetes"
4. Click "Apply & Restart"

### 2. Verify Cluster Access
```bash
kubectl cluster-info
kubectl get nodes
```

### 3. Deploy Grafana
```bash
# Create namespace and deploy
make deploy

# Check status
make status
```

### 4. Access Grafana
```bash
# Port forward to localhost
make port-forward

# Or access via NodePort (if you know your Docker Desktop IP)
# Usually http://localhost:14000
```

## Storage Configuration

### Current Setup
- **Grafana Data**: `/tmp/grafana-data` on host
- **Plugins**: `/tmp/grafana-plugins` on host
- **Database**: SQLite stored in persistent volume

### Customizing Storage Paths
Edit `k8s/storage.yaml` and change the `hostPath` paths:

```yaml
hostPath:
  path: /Users/yourusername/grafana-data  # macOS
  # or
  path: C:\grafana-data                   # Windows
  # or  
  path: /home/yourusername/grafana-data  # Linux
```

## Discovering Prometheus Services

### 1. Run Discovery Script
```bash
chmod +x scripts/discover-prometheus.sh
./scripts/discover-prometheus.sh
```

### 2. Update Data Source Configuration
Based on the discovery results, update `k8s/datasources.yaml`:

```yaml
datasources:
  - name: Prometheus
    type: prometheus
    access: proxy
    url: http://<actual-service-name>:<port>
    isDefault: true
```

### 3. Redeploy Configuration
```bash
kubectl apply -f k8s/datasources.yaml -n grafana
```

## Troubleshooting Docker Desktop

### Common Issues

1. **Port Already in Use**
   ```bash
   # Check what's using port 14000
   lsof -i :14000
   # Or on Windows: netstat -ano | findstr :14000
   ```

2. **Storage Issues**
   ```bash
   # Check if directories exist
   ls -la /tmp/grafana-*
   
   # Create if missing
   mkdir -p /tmp/grafana-data /tmp/grafana-plugins
   ```

3. **Resource Constraints**
   - Increase Docker Desktop memory (8GB+ recommended)
   - Increase CPU allocation (4+ cores recommended)

4. **Pod Stuck in Pending**
   ```bash
   kubectl describe pod -n grafana <pod-name>
   # Look for storage or resource issues
   ```

### Debug Commands

```bash
# Check Docker Desktop resources
docker system df

# Check Kubernetes resources
kubectl top nodes
kubectl top pods -n grafana

# Check storage
kubectl get pv
kubectl get pvc -n grafana
```

## Performance Optimization

### Docker Desktop Settings
1. **Memory**: 8GB+ for comfortable operation
2. **CPU**: 4+ cores recommended
3. **Disk**: SSD preferred for storage performance
4. **Swap**: 2GB+ for memory management

### Grafana Settings
- Resource limits are conservative for Docker Desktop
- Can be increased if you have more resources
- Monitor resource usage with `make resources`

## Data Persistence

### Backup Strategy
```bash
# Backup Grafana data directory
cp -r /tmp/grafana-data /backup/grafana-$(date +%Y%m%d)

# Backup configuration
kubectl get configmap -n grafana -o yaml > backup/configmaps-$(date +%Y%m%d).yaml
```

### Restore Strategy
```bash
# Restore data directory
cp -r /backup/grafana-<date> /tmp/grafana-data

# Restore configuration
kubectl apply -f backup/configmaps-<date>.yaml
```

## Development Workflow

### Local Testing
1. Make changes to manifests
2. Test with `kubectl apply --dry-run=client`
3. Deploy with `make deploy`
4. Verify with `make status`

### Iterative Development
```bash
# Watch logs while making changes
make logs

# Quick restart for config changes
kubectl rollout restart deployment/grafana -n grafana
```

## Next Steps

1. **Deploy Grafana**: `make deploy`
2. **Discover Prometheus**: Run discovery script
3. **Configure Data Sources**: Update with actual Prometheus endpoints
4. **Access Dashboard**: Port forward and login
5. **Create Dashboards**: Start building your monitoring views

## Support

For Docker Desktop specific issues:
1. Check Docker Desktop logs
2. Verify Kubernetes is enabled and running
3. Check resource allocation
4. Review this troubleshooting guide
