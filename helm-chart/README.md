# OpenTelemetry Observability Stack - Helm Chart

A production-ready Kubernetes deployment of OpenTelemetry Collector, Prometheus, and Grafana.

## ✨ Features

- 📊 **OpenTelemetry Collector** - Receive, process, and export telemetry data
- 📈 **Prometheus** - Metrics storage and monitoring with optional persistence
- 📉 **Grafana** - Visualization and dashboards with pre-configured datasources
- 🔧 **ConfigMap Management** - Easy configuration via mounted config files
- 🌐 **External LoadBalancer** - Expose collector externally with static IP
- 🔐 **Automatic TLS Certificates** - via cert-manager integration
- 🌍 **DNS Management** - Automatic DNS entries via external-dns
- ⚡ **Production Ready** - Health checks, resource limits, and HA support

## 📁 Repository Structure

```
helm-chart/
├── otel-observability/              # Main Helm chart
│   ├── Chart.yaml                   # Chart metadata
│   ├── values.yaml                  # Default values
│   ├── values-production.yaml       # Production example
│   ├── values-external-lb.yaml      # External LB example
│   ├── config/                      # Configuration files
│   │   ├── otel/                    # OTel Collector config
│   │   ├── prometheus/              # Prometheus config
│   │   └── grafana/                 # Grafana datasources & dashboards
│   └── templates/                   # Kubernetes manifests
│       ├── deployment-*.yaml        # Deployments
│       ├── service.yaml             # Services
│       ├── configmap-*.yaml         # ConfigMaps
│       ├── certificate.yaml         # TLS certificate (cert-manager)
│       ├── ingress.yaml             # Ingress (optional)
│       └── pvc-prometheus.yaml      # Prometheus persistence
├── INSTALL.md                       # Installation guide
├── MIGRATION_GUIDE.md               # From docker-compose migration
├── EXTERNAL_LB_GUIDE.md             # External access setup
├── EXTERNAL_LB_SUMMARY.md           # External LB feature summary
├── USAGE_EXAMPLES.md                # Usage examples
├── QUICK_REFERENCE.md               # Quick reference card
└── setup-external-lb.ps1            # Automated setup script
```

## 🚀 Quick Start

### Basic Installation

```bash
cd helm-chart
helm install otel-stack otel-observability
```

### With External LoadBalancer (Azure)

```bash
helm install otel-stack otel-observability \
  --set otelCollector.service.type=LoadBalancer \
  --set otelCollector.service.loadBalancerIP="10.224.0.213" \
  --set otelCollector.service.annotations."service\.beta\.kubernetes\.io/azure-load-balancer-internal"="true" \
  --set otelCollector.tls.enabled=true \
  --set otelCollector.tls.certManager.enabled=true \
  --set otelCollector.dns.enabled=true \
  --set otelCollector.dns.hostname="otel.example.com"
```

Or use the example values file:

```bash
helm install otel-stack otel-observability -f otel-observability/values-external-lb.yaml
```

### Automated Setup (PowerShell)

```powershell
.\setup-external-lb.ps1
```

## 📖 Documentation

| Document | Description |
|----------|-------------|
| [INSTALL.md](INSTALL.md) | Quick installation guide |
| [otel-observability/README.md](otel-observability/README.md) | Complete chart documentation |
| [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md) | Migration from docker-compose |
| [EXTERNAL_LB_GUIDE.md](EXTERNAL_LB_GUIDE.md) | **External LoadBalancer setup** |
| [EXTERNAL_LB_SUMMARY.md](EXTERNAL_LB_SUMMARY.md) | External LB feature overview |
| [USAGE_EXAMPLES.md](USAGE_EXAMPLES.md) | Usage examples and scenarios |
| [QUICK_REFERENCE.md](QUICK_REFERENCE.md) | Quick reference card |

## 🔧 Configuration

### Expose OTel Collector Externally

The chart supports exposing the OpenTelemetry Collector via LoadBalancer with:
- Static IP assignment
- Cloud provider annotations (Azure, AWS, GCP)
- Automatic TLS certificate generation
- DNS entry creation

**Example for Azure:**

```yaml
otelCollector:
  service:
    type: LoadBalancer
    loadBalancerIP: "10.224.0.213"
    annotations:
      service.beta.kubernetes.io/azure-load-balancer-internal: "true"
  
  tls:
    enabled: true
    certManager:
      enabled: true
      issuerName: "letsencrypt-prod"
      issuerKind: "ClusterIssuer"
  
  dns:
    enabled: true
    hostname: "otel.example.com"
    annotations:
      external-dns.alpha.kubernetes.io/hostname: "otel.example.com"
```

See [EXTERNAL_LB_GUIDE.md](EXTERNAL_LB_GUIDE.md) for complete details.

### Enable Prometheus Persistence

```yaml
prometheus:
  persistence:
    enabled: true
    size: 50Gi
    storageClass: "managed-premium"
```

### Configure Grafana

```yaml
grafana:
  adminPassword: "YourSecurePassword"
  service:
    type: LoadBalancer  # or ClusterIP with Ingress
```

## 🌐 Accessing Services

### Port-Forward (Development)

```bash
# Grafana
kubectl port-forward svc/otel-stack-otel-observability-grafana 3000:3000

# Prometheus
kubectl port-forward svc/otel-stack-otel-observability-prometheus 9090:9090

# OTel Collector
kubectl port-forward svc/otel-stack-otel-observability-otel-collector 4318:4318
```

### External Access (Production)

Configure LoadBalancer service with static IP and TLS. See [EXTERNAL_LB_GUIDE.md](EXTERNAL_LB_GUIDE.md).

## 📊 Sending Telemetry Data

### From Application

```python
from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter

exporter = OTLPSpanExporter(
    endpoint="https://otel.example.com:4317",  # External endpoint
    # or "http://otel-stack-otel-observability-otel-collector:4317"  # Internal
)
```

### From Docker

```bash
docker run --rm \
  -e OTEL_EXPORTER_OTLP_ENDPOINT=https://otel.example.com:4318 \
  your-instrumented-app
```

## 🛠️ Management

### Upgrade

```bash
helm upgrade otel-stack otel-observability
```

### Update Configuration

1. Edit files in `otel-observability/config/`
2. Run: `helm upgrade otel-stack otel-observability`

### Uninstall

```bash
helm uninstall otel-stack
```

## 🔐 Prerequisites for External LoadBalancer

1. **Kubernetes cluster** with LoadBalancer support (AKS, EKS, GKE)
2. **cert-manager** (for TLS certificates):
   ```bash
   kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.0/cert-manager.yaml
   ```
3. **ClusterIssuer** configured (e.g., Let's Encrypt)
4. **external-dns** (optional, for automatic DNS) - [Setup Guide](https://github.com/kubernetes-sigs/external-dns)

## 💡 Example Configurations

### Azure Internal LoadBalancer

See [values-external-lb.yaml](otel-observability/values-external-lb.yaml)

### AWS Network Load Balancer

```yaml
otelCollector:
  service:
    type: LoadBalancer
    annotations:
      service.beta.kubernetes.io/aws-load-balancer-type: "nlb"
      service.beta.kubernetes.io/aws-load-balancer-internal: "true"
```

### GCP Internal Load Balancer

```yaml
otelCollector:
  service:
    type: LoadBalancer
    annotations:
      cloud.google.com/load-balancer-type: "Internal"
```

## 🐛 Troubleshooting

```bash
# Check pod status
kubectl get pods -l app.kubernetes.io/name=otel-observability

# View logs
kubectl logs -l app.kubernetes.io/component=otel-collector
kubectl logs -l app.kubernetes.io/component=prometheus
kubectl logs -l app.kubernetes.io/component=grafana

# Check service
kubectl get svc -l app.kubernetes.io/component=otel-collector

# Check certificate (if TLS enabled)
kubectl get certificate
kubectl describe certificate

# Validate chart
helm lint otel-observability
```

## 📝 Key Configuration Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `otelCollector.service.type` | Service type (ClusterIP/LoadBalancer) | `ClusterIP` |
| `otelCollector.service.loadBalancerIP` | Static IP for LoadBalancer | `""` |
| `otelCollector.service.annotations` | Service annotations | `{}` |
| `otelCollector.tls.enabled` | Enable TLS | `false` |
| `otelCollector.tls.certManager.enabled` | Use cert-manager | `false` |
| `otelCollector.dns.enabled` | Enable DNS annotations | `false` |
| `otelCollector.dns.hostname` | DNS hostname | `""` |
| `prometheus.persistence.enabled` | Enable persistence | `false` |
| `grafana.adminPassword` | Admin password | `"admin"` |

See [values.yaml](otel-observability/values.yaml) for complete list.

## 🔄 Migration from Docker Compose

This chart replicates the functionality of the docker-compose.yaml setup with Kubernetes-native features:

- ConfigMaps replace bind mounts
- Services replace bridge network
- PersistentVolumeClaims replace local volumes
- LoadBalancer/Ingress replace port mappings

See [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md) for detailed comparison.

## 🎯 Production Considerations

- ✅ Use specific image tags (not `latest`)
- ✅ Enable Prometheus persistence
- ✅ Configure proper resource limits
- ✅ Use Kubernetes Secrets for passwords
- ✅ Enable TLS for external endpoints
- ✅ Set up backup for Prometheus data
- ✅ Configure monitoring and alerting
- ✅ Use NetworkPolicies for security

See [values-production.yaml](otel-observability/values-production.yaml) for production example.

## 📚 Additional Resources

- [OpenTelemetry Documentation](https://opentelemetry.io/docs/)
- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Documentation](https://grafana.com/docs/)
- [cert-manager Documentation](https://cert-manager.io/docs/)
- [external-dns Documentation](https://github.com/kubernetes-sigs/external-dns)

## 🤝 Support

For issues or questions:
1. Check [QUICK_REFERENCE.md](QUICK_REFERENCE.md) for common commands
2. Review [EXTERNAL_LB_GUIDE.md](EXTERNAL_LB_GUIDE.md) for external access issues
3. Examine [USAGE_EXAMPLES.md](USAGE_EXAMPLES.md) for usage patterns

## 📄 License

See [LICENSE](../LICENSE) file for details.
