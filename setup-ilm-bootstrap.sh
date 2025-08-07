#!/bin/bash

echo "=== Day 5: Setting up ILM Bootstrap ==="

# Create initial write index
curl -X PUT "http://localhost:9200/security-logs-000001" \
  -H 'Content-Type: application/json' \
  -d '{
    "aliases": {
      "security-logs-write": {
        "is_write_index": true
      },
      "security-logs-read": {}
    }
  }'

# Create initial alerts index
curl -X PUT "http://localhost:9200/security-alerts-000001" \
  -H 'Content-Type: application/json' \
  -d '{
    "aliases": {
      "security-alerts-write": {
        "is_write_index": true
      },
      "security-alerts-read": {}
    }
  }'

echo "ILM Bootstrap completed!"

# Check ILM status
curl -X GET "http://localhost:9200/_ilm/status?pretty"

# Verify indices
curl -X GET "http://localhost:9200/_cat/indices/security-*?v&s=index"

# Check aliases
curl -X GET "http://localhost:9200/_cat/aliases/security-*?v"
