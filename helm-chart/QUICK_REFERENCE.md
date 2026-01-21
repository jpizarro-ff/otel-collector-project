# Quick Reference Card

## Installation
```bash
# Basic install
helm install my-otel otel-observability

# With custom values
helm install my-otel otel-observability -f custom-values.yaml

# In specific namespace
helm install my-otel otel-observability -n observability --create-namespace
```

## Accessing Services

| Service | Command |
|---------|---------|
| **Grafana** | `kubectl port-forward svc/my-otel-otel-observability-grafana 3000:3000` |
| **Prometheus** | `kubectl port-forward svc/my-otel-otel-observability-prometheus 9090:9090` |
| **OTel Collector (gRPC)** | `kubectl port-forward svc/my-otel-otel-observability-otel-collector 4317:4317` |
| **OTel Collector (HTTP)** | `kubectl port-forward svc/my-otel-otel-observability-otel-collector 4318:4318` |

**Grafana Login**: admin / admin (or custom password from values)

## Management Commands

```bash
# Check status
kubectl get pods -l app.kubernetes.io/name=otel-observability

# View logs
kubectl logs -l app.kubernetes.io/component=otel-collector
kubectl logs -l app.kubernetes.io/component=prometheus
kubectl logs -l app.kubernetes.io/component=grafana

# Upgrade
helm upgrade my-otel otel-observability

# Rollback
helm rollback my-otel

# Uninstall
helm uninstall my-otel
```

## Service Endpoints (Internal)

| Service | Internal DNS | Port | Purpose |
|---------|-------------|------|---------|
| OTel Collector | `my-otel-otel-observability-otel-collector` | 4317 | OTLP gRPC |
| OTel Collector | `my-otel-otel-observability-otel-collector` | 4318 | OTLP HTTP |
| OTel Collector | `my-otel-otel-observability-otel-collector` | 8889 | Prometheus exporter |
| Prometheus | `my-otel-otel-observability-prometheus` | 9090 | Prometheus API |
| Grafana | `my-otel-otel-observability-grafana` | 3000 | Web UI |

## Common Configuration Overrides

### Enable Prometheus Persistence
```yaml
prometheus:
  persistence:
    enabled: true
    size: 50Gi
```

### Change Grafana Password
```yaml
grafana:
  adminPassword: "newpassword"
```

### Adjust Resources
```yaml
otelCollector:
  resources:
    limits:
      cpu: 1000m
      memory: 1Gi
```

### Enable Ingress
```yaml
ingress:
  enabled: true
  hosts:
    - host: grafana.example.com
      paths:
        - path: /
          pathType: Prefix
```

## Troubleshooting

```bash
# Check pod status
kubectl get pods -l app.kubernetes.io/name=otel-observability

# Describe pod
kubectl describe pod <pod-name>

# Check ConfigMaps
kubectl get configmaps -l app.kubernetes.io/name=otel-observability

# View ConfigMap content
kubectl get configmap my-otel-otel-observability-otel-config -o yaml

# Check events
kubectl get events --sort-by='.lastTimestamp'

# Validate chart
helm lint otel-observability

# Dry-run upgrade
helm upgrade my-otel otel-observability --dry-run --debug
```

## Configuration Files Location

All config files are in `otel-observability/config/`:
- `config/otel/otel-collector-config.yaml` - OTel Collector configuration
- `config/prometheus/prometheus.yaml` - Prometheus scrape config
- `config/grafana/datasources/datasource.yml` - Grafana datasource
- `config/grafana/dashboards/otel-metrics.json` - Grafana dashboard

After editing config files, upgrade the release:
```bash
helm upgrade my-otel otel-observability
```

## Port Reference

| Port | Service | Protocol | Purpose |
|------|---------|----------|---------|
| 4317 | OTel Collector | gRPC | OTLP receiver |
| 4318 | OTel Collector | HTTP | OTLP receiver |
| 8888 | OTel Collector | HTTP | Internal metrics |
| 8889 | OTel Collector | HTTP | Prometheus exporter |
| 13133 | OTel Collector | HTTP | Health check |
| 9090 | Prometheus | HTTP | Web UI / API |
| 3000 | Grafana | HTTP | Web UI |

## Resource Defaults

| Component | CPU Request | CPU Limit | Memory Request | Memory Limit |
|-----------|-------------|-----------|----------------|--------------|
| OTel Collector | 200m | 500m | 256Mi | 512Mi |
| Prometheus | 200m | 500m | 256Mi | 512Mi |
| Grafana | 100m | 500m | 128Mi | 512Mi |

## Files Overview

| File | Purpose |
|------|---------|
| `Chart.yaml` | Chart metadata |
| `values.yaml` | Default configuration |
| `values-production.yaml` | Production example |
| `templates/*.yaml` | Kubernetes manifests |
| `config/**/*` | Application configs |
| `README.md` | Full documentation |
| `INSTALL.md` | Installation guide |
| `MIGRATION_GUIDE.md` | Detailed migration info |
| `USAGE_EXAMPLES.md` | Usage examples |
