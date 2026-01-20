#!/bin/bash

# Validate OpenTelemetry Collector configuration files

CONFIG_FILES=("config/otel-collector-config.yaml" "config/otel-collector-config.dev.yaml" "config/otel-collector-config.prod.yaml")

for CONFIG_FILE in "${CONFIG_FILES[@]}"; do
    if [ -f "$CONFIG_FILE" ]; then
        echo "Validating $CONFIG_FILE..."
        # Use a command to validate the YAML configuration
        # Assuming 'otelcol validate' is a command that validates the config
        otelcol validate "$CONFIG_FILE"
        if [ $? -ne 0 ]; then
            echo "Validation failed for $CONFIG_FILE"
            exit 1
        else
            echo "Validation succeeded for $CONFIG_FILE"
        fi
    else
        echo "$CONFIG_FILE does not exist."
    fi
done

echo "All configuration files validated successfully."