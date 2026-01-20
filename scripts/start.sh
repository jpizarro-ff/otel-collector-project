#!/bin/bash

# Start the OpenTelemetry Collector with the specified configuration
CONFIG_FILE="./config/otel-collector-config.yaml"

# Check if the configuration file exists
if [ ! -f "$CONFIG_FILE" ]; then
  echo "Configuration file not found: $CONFIG_FILE"
  exit 1
fi

# Run the OpenTelemetry Collector
otelcol --config "$CONFIG_FILE"