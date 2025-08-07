#!/bin/bash

echo "=== Week 2, Day 2: Schema Implementation ==="
echo "Setting up unified schema and advanced log processing..."

# Stop any existing containers
docker-compose down

# Start fresh
echo "Starting services with health checks..."
docker-compose up -d

# Wait for Elasticsearch to be healthy
echo "Waiting for Elasticsearch to be ready..."
until curl -s "http://localhost:9200/_cluster/health" | grep -q '"status":"green"'; do
  echo "Waiting for Elasticsearch..."
  sleep 10
done

echo "Elasticsearch is ready!"

# Apply index template
echo "Applying unified schema index template..."
curl -X PUT "localhost:9200/_index_template/security-logs-unified" \
  -H 'Content-Type: application/json' \
  -d @config/security-logs-index-template.json

# Wait for Logstash to be ready
echo "Waiting for Logstash to start..."
sleep 30

# Generate test data for SSH
echo "Generating SSH test events..."
# Failed login attempt
timeout 5s ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -p 2222 invaliduser@localhost 2>/dev/null || true

# Successful login
echo "testpass123" | timeout 10s ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -p 2222 testuser@localhost "echo 'SSH test successful'; exit" 2>/dev/null || true

# Generate web test events
echo "Generating web test events..."
curl -s http://localhost:8080/ > /dev/null
curl -s http://localhost:8080/admin > /dev/null
curl -s http://localhost:8080/nonexistent > /dev/null
curl -s -X POST http://localhost:8080/api > /dev/null

echo "Waiting for log processing..."
sleep 15

# Check if data is being processed
echo "Checking processed logs..."
curl -s "http://localhost:9200/security-logs-*/_search?size=0" | jq '.hits.total.value'

echo "=== Setup Complete ==="
echo "Kibana: http://localhost:5601"
echo "Elasticsearch: http://localhost:9200"
echo "Check logs with: curl 'http://localhost:9200/security-logs-*/_search?pretty&size=5'"
