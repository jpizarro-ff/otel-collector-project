# OpenTelemetry Observability Stack Helm Chart

This Helm chart deploys a complete observability stack including OpenTelemetry Collector, Prometheus, and Grafana on Kubernetes.

## Components

- **OpenTelemetry Collector**: Receives, processes, and exports telemetry data
- **Prometheus**: Metrics storage and monitoring
- **Grafana**: Visualization and dashboards

## Prerequisites

- Kubernetes 1.19+
- Helm 3.0+

## Installation

### Install from local directory

```bash
helm install otel-observability ./otel-observability
```

### Install with custom values

```bash
helm install otel-observability ./otel-observability -f custom-values.yaml
```

### Install in a specific namespace

```bash
kubectl create namespace observability
helm install otel-observability ./otel-observability -n observability
```

## Features

- ✅ OpenTelemetry Collector with OTLP gRPC and HTTP receivers
- ✅ Prometheus for metrics storage and querying
- ✅ Grafana with pre-configured dashboards
- ✅ ConfigMaps for easy configuration management
- ✅ Optional persistent storage for Prometheus
- ✅ **External LoadBalancer support with static IP**
- ✅ **Automatic TLS certificate generation via cert-manager**
- ✅ **DNS entry creation via external-dns**
- ✅ Health checks and resource limits
- ✅ Production-ready configurations

## Configuration

The following table lists the configurable parameters and their default values:

| Parameter | Description | Default |
|-----------|-------------|---------|
| `replicaCount` | Number of replicas for each component | `1` |
| `otelCollector.image.repository` | OpenTelemetry Collector image repository | `otel/opentelemetry-collector-contrib` |
| `otelCollector.image.tag` | OpenTelemetry Collector image tag | `latest` |
| `otelCollector.service.type` | Kubernetes service type | `ClusterIP` |
| `otelCollector.service.ports.grpc` | OTLP gRPC receiver port | `4317` |
| `otelCollector.service.ports.http` | OTLP HTTP receiver port | `4318` |
| `otelCollector.service.loadBalancerIP` | Static IP for LoadBalancer | `""` |
| `otelCollector.service.annotations` | Service annotations (e.g., Azure LB) | `{}` |
| `otelCollector.tls.enabled` | Enable TLS for collector | `false` |
| `otelCollector.tls.certManager.enabled` | Use cert-manager for certificates | `false` |
| `otelCollector.dns.enabled` | Enable DNS annotations | `false` |
| `otelCollector.dns.hostname` | DNS hostname for collector | `""` |
| `prometheus.image.repository` | Prometheus image repository | `prom/prometheus` |
| `prometheus.image.tag` | Prometheus image tag | `latest` |
| `prometheus.service.type` | Kubernetes service type | `ClusterIP` |
| `prometheus.service.port` | Prometheus service port | `9090` |
| `prometheus.persistence.enabled` | Enable persistent storage | `false` |
| `prometheus.persistence.size` | Size of persistent volume | `8Gi` |
| `grafana.image.repository` | Grafana image repository | `grafana/grafana` |
| `grafana.image.tag` | Grafana image tag | `latest` |
| `grafana.service.type` | Kubernetes service type | `LoadBalancer` |
| `grafana.service.port` | Grafana service port | `3000` |
| `grafana.adminPassword` | Grafana admin password | `admin` |

## Accessing Services

### Grafana

If using LoadBalancer:
```bash
kubectl get svc otel-observability-grafana
```

If using port-forward:
```bash
kubectl port-forward svc/otel-observability-grafana 3000:3000
```

Access at: http://localhost:3000
- Username: `admin`
- Password: `admin` (or custom value from values.yaml)

### Prometheus

```bash
kubectl port-forward svc/otel-observability-prometheus 9090:9090
```

Access at: http://localhost:9090

### OpenTelemetry Collector

#### Internal Access (ClusterIP)
The collector is accessible within the cluster at:
- OTLP gRPC: `otel-observability-otel-collector:4317`
- OTLP HTTP: `otel-observability-otel-collector:4318`

#### External Access (LoadBalancer)
For external access with LoadBalancer, TLS, and DNS, see [External LoadBalancer Guide](../../EXTERNAL_LB_GUIDE.md).

Quick example:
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
  dns:
    enabled: true
    hostname: "otel.example.com"
```

## Configuration Files

The chart includes ConfigMaps for:
- OpenTelemetry Collector configuration (`config/otel/otel-collector-config.yaml`)
- Prometheus scrape configuration (`config/prometheus/prometheus.yaml`)
- Grafana datasources (`config/grafana/datasources/datasource.yml`)
- Grafana dashboards (`config/grafana/dashboards/otel-metrics.json`)

To modify these configurations, edit the files in the `config/` directory and upgrade the release:

```bash
helm upgrade otel-observability ./otel-observability
```

## Uninstalling

```bash
helm uninstall otel-observability
```

## Troubleshooting

### Check pod status
```bash
kubectl get pods
```

### View logs
```bash
kubectl logs -l app.kubernetes.io/name=otel-observability -l app.kubernetes.io/component=otel-collector
kubectl logs -l app.kubernetes.io/name=otel-observability -l app.kubernetes.io/component=prometheus
kubectl logs -l app.kubernetes.io/name=otel-observability -l app.kubernetes.io/component=grafana
```

### Describe resources
```bash
kubectl describe deployment otel-observability-otel-collector
kubectl describe service otel-observability-otel-collector
```
