#!/bin/bash

echo "Setting up Week 2 - Data Normalization & Storage"

# Start services
docker-compose up -d

# Wait for Elasticsearch
echo "Waiting for Elasticsearch..."
sleep 30

# Create ILM policy
echo "Creating ILM policy..."
curl -X PUT "localhost:9200/_ilm/policy/security-logs-policy" \
  -H 'Content-Type: application/json' \
  -d @config/ilm-policy.json

# Create index template
echo "Creating index template..."
curl -X PUT "localhost:9200/_index_template/security-logs-template" \
  -H 'Content-Type: application/json' \
  -d @config/index-template.json

echo "Week 2 setup complete!"
echo "Access Kibana at: http://localhost:5601"
echo "Elasticsearch at: http://localhost:9200"

# Generate some test logs
echo "Generating test SSH traffic..."
ssh -p 2222 testuser@localhost "echo 'Test login successful'" 2>/dev/null &

echo "Generating test web traffic..."
for i in {1..10}; do
  curl -s http://localhost:8080/ > /dev/null
  curl -s http://localhost:8080/nonexistent > /dev/null
done

echo "Test data generated. Check Kibana for results!"

