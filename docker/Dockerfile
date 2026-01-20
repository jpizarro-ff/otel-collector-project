FROM otel/opentelemetry-collector:latest

# Copy the configuration files into the container
COPY ../config/otel-collector-config.yaml /etc/otel-collector-config.yaml
COPY ../config/otel-collector-config.dev.yaml /etc/otel-collector-config.dev.yaml
COPY ../config/otel-collector-config.prod.yaml /etc/otel-collector-config.prod.yaml

# Set the entry point for the container
ENTRYPOINT ["/otelcontribcol", "--config", "/etc/otel-collector-config.yaml"]