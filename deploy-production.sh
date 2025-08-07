#!/bin/bash

echo "=== AutoSentry Production Deployment ==="

# Check prerequisites
echo "1. Checking prerequisites..."
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "Error: Docker Compose is not installed"
    exit 1
fi

# Generate SSL certificates
echo "2. Generating SSL certificates..."
if [ ! -d "config/certs" ]; then
    ./generate-ssl-certs.sh
fi

# Create backup directory
echo "3. Setting up backup infrastructure..."
mkdir -p backups
mkdir -p logs/production

# Stop any existing development environment
echo "4. Stopping development environment..."
docker-compose down 2>/dev/null || true

# Deploy production environment
echo "5. Deploying production cluster..."
docker-compose -f docker-compose-production.yml up -d

# Wait for cluster to be ready
echo "6. Waiting for cluster initialization..."
sleep 60

# Verify cluster health
echo "7. Verifying cluster health..."
for i in {1..30}; do
    if curl -s "http://localhost:9200/_cluster/health" | grep -q '"status":"green\|yellow"'; then
        echo "✅ Cluster is healthy!"
        break
    fi
    echo "Waiting for cluster... ($i/30)"
    sleep 10
done

# Apply production settings
echo "8. Applying production configuration..."
curl -X PUT "http://localhost:9200/_cluster/settings" \
  -H 'Content-Type: application/json' \
  -d '{
    "persistent": {
      "cluster.routing.allocation.disk.threshold.enabled": true,
      "cluster.routing.allocation.disk.watermark.low": "85%",
      "cluster.routing.allocation.disk.watermark.high": "90%",
      "cluster.routing.allocation.disk.watermark.flood_stage": "95%"
    }
  }'

# Verify ILM policies are applied
echo "9. Verifying ILM configuration..."
curl -X GET "http://localhost:9200/_ilm/policy?pretty"

# Run initial system health check
echo "10. Running system health check..."
./monitor-production-health.sh

echo "=== Production Deployment Complete! ==="
echo "Kibana: http://localhost:5601"
echo "Elasticsearch: http://localhost:9200"
echo "Monitoring: ./monitor-production-health.sh"
echo "Backup: ./backup-security-platform.sh"
