# Grafana Deployment Guide

## Prerequisites

1. **Kubernetes Cluster**: Ensure you have access to a Kubernetes cluster
2. **kubectl**: Configured to access your cluster
3. **Storage**: Your cluster should support persistent volumes
4. **Ports**: Ensure ports 14000-14500 are available

## Quick Deployment

### Option 1: Using Helm (Recommended)

```bash
# Add Grafana Helm repository
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

# Deploy using custom values
helm install grafana grafana/grafana \
  --namespace grafana \
  --create-namespace \
  -f helm-values.yaml

# Check deployment status
kubectl get pods -n grafana
```

### Option 2: Using kubectl manifests

```bash
# Deploy all resources
make deploy

# Or manually:
kubectl apply -f k8s/ -n grafana
```

## Accessing Grafana

### Port Forward (Local Access)
```bash
make port-forward
# Or manually:
kubectl port-forward -n grafana svc/grafana-nodeport 14000:3000
```

### NodePort Access (Cluster Access)
- Grafana UI: `http://<node-ip>:14000`
- Metrics: `http://<node-ip>:14001`

### Login Credentials
- **Username**: `admin`
- **Password**: `admin`

## Configuration

### Data Sources
- Prometheus is automatically configured as the default data source
- URL: `http://prometheus:9090` (adjust based on your Prometheus service name)

### Storage
- **Dashboards**: 5Gi persistent volume
- **Plugins**: 1Gi persistent volume
- **Database**: SQLite (stored in persistent volume)

### Resource Limits
- **CPU**: 250m request, 500m limit
- **Memory**: 256Mi request, 512Mi limit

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

# Clean up
make clean
```

## Troubleshooting

### Common Issues

1. **Pod Not Starting**
   ```bash
   kubectl describe pod -n grafana <pod-name>
   kubectl logs -n grafana <pod-name>
   ```

2. **Storage Issues**
   ```bash
   kubectl get pvc -n grafana
   kubectl describe pvc -n grafana <pvc-name>
   ```

3. **Prometheus Connection**
   - Verify Prometheus service exists and is accessible
   - Check network policies
   - Verify service endpoints

4. **Port Access Issues**
   - Ensure ports 14000-14500 are not blocked
   - Check firewall rules
   - Verify NodePort range configuration

### Debug Commands

```bash
# Check all resources
kubectl get all -n grafana

# Check events
kubectl get events -n grafana

# Check service endpoints
kubectl get endpoints -n grafana

# Check ConfigMaps
kubectl get configmap -n grafana -o yaml
```

## Customization

### Adding Data Sources
Edit `k8s/datasources.yaml` or update the Helm values file.

### Modifying Configuration
Edit `k8s/configmap.yaml` or update the Helm values file.

### Changing Resource Limits
Update the deployment manifest or Helm values file.

## Security Considerations

- **Admin Password**: Change from default `admin/admin`
- **Network Policies**: Consider implementing network policies
- **RBAC**: Review and adjust service account permissions
- **HTTPS**: Enable in production environments

## Monitoring

### Self-Monitoring
- Grafana provides its own metrics at `/metrics` endpoint
- Resource usage can be monitored via `kubectl top`

### Future Enhancements
- Integration with cluster monitoring
- Alerting system setup
- Dashboard backup automation

## Backup and Recovery

### Manual Backup
```bash
# Export dashboards (future enhancement)
# This will be implemented in future versions
```

### Recovery
- Persistent volumes ensure data persistence
- Configuration is stored in ConfigMaps
- Re-deploy using the same manifests

## Support

For issues or questions:
1. Check the troubleshooting section
2. Review Kubernetes events and logs
3. Verify cluster resources and storage
4. Check network connectivity and policies
