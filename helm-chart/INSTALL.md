# Quick Installation Guide

## Install the Helm Chart

```bash
# Navigate to the helm chart directory
cd helm-chart

# Install the chart with default values
helm install otel-stack otel-observability

# Or install in a specific namespace
kubectl create namespace observability
helm install otel-stack otel-observability -n observability
```

## Verify Installation

```bash
# Check pods are running
kubectl get pods

# Check services
kubectl get svc

# Expected output:
# - otel-stack-otel-observability-otel-collector
# - otel-stack-otel-observability-prometheus
# - otel-stack-otel-observability-grafana
```

## Access Grafana

```bash
# Get the LoadBalancer IP (if using LoadBalancer service type)
kubectl get svc otel-stack-otel-observability-grafana

# Or use port-forward
kubectl port-forward svc/otel-stack-otel-observability-grafana 3000:3000
```

Open browser to http://localhost:3000
- Username: `admin`
- Password: `admin`

## Send Test Data

You can send test telemetry data to the collector:

```bash
# Get the collector service endpoint
kubectl get svc otel-stack-otel-observability-otel-collector

# Port-forward to access locally
kubectl port-forward svc/otel-stack-otel-observability-otel-collector 4317:4317 4318:4318
```

Then configure your application to send data to:
- gRPC: `localhost:4317`
- HTTP: `localhost:4318`

## Customize Installation

Create a `custom-values.yaml`:

```yaml
grafana:
  adminPassword: "mySecurePassword"
  service:
    type: NodePort

prometheus:
  persistence:
    enabled: true
    size: 20Gi
```

Install with custom values:
```bash
helm install otel-stack otel-observability -f custom-values.yaml
```

## Upgrade

After modifying config files or values:

```bash
helm upgrade otel-stack otel-observability
```

## Uninstall

```bash
helm uninstall otel-stack
```
