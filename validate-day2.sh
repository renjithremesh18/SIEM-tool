#!/bin/bash

echo "=== Day 2 Validation Tests ==="

# Test 1: Check if index template exists
echo "1. Testing index template..."
TEMPLATE_CHECK=$(curl -s "http://localhost:9200/_index_template/security-logs-unified" | jq -r '.index_templates | length')
if [ "$TEMPLATE_CHECK" -eq 1 ]; then
  echo "✅ Index template created successfully"
else
  echo "❌ Index template not found"
fi

# Test 2: Check if logs are being indexed
echo "2. Testing log ingestion..."
LOG_COUNT=$(curl -s "http://localhost:9200/security-logs-*/_search?size=0" | jq -r '.hits.total.value')
if [ "$LOG_COUNT" -gt 0 ]; then
  echo "✅ Logs are being indexed (count: $LOG_COUNT)"
else
  echo "❌ No logs found"
fi

# Test 3: Check schema compliance - verify unified fields exist
echo "3. Testing schema compliance..."
SCHEMA_CHECK=$(curl -s "http://localhost:9200/security-logs-*/_search?size=1" | jq -r '.hits.hits[0]._source | has("event") and has("log") and has("@timestamp")')
if [ "$SCHEMA_CHECK" = "true" ]; then
  echo "✅ Unified schema fields present"
else
  echo "❌ Schema fields missing"
fi

# Test 4: Check SSH log processing
echo "4. Testing SSH log processing..."
SSH_LOGS=$(curl -s "http://localhost:9200/security-logs-*/_search" -H 'Content-Type: application/json' -d'
{
  "query": {"term": {"log.source": "ssh"}},
  "size": 1
}' | jq -r '.hits.total.value')
if [ "$SSH_LOGS" -gt 0 ]; then
  echo "✅ SSH logs processed with unified schema"
else
  echo "❌ No SSH logs found"
fi

# Test 5: Check web log processing  
echo "5. Testing web log processing..."
WEB_LOGS=$(curl -s "http://localhost:9200/security-logs-*/_search" -H 'Content-Type: application/json' -d'
{
  "query": {"term": {"log.source": "nginx"}},
  "size": 1
}' | jq -r '.hits.total.value')
if [ "$WEB_LOGS" -gt 0 ]; then
  echo "✅ Web logs processed with unified schema"
else
  echo "❌ No web logs found"
fi

# Test 6: Check enrichment (GeoIP)
echo "6. Testing log enrichment..."
GEO_ENRICHED=$(curl -s "http://localhost:9200/security-logs-*/_search" -H 'Content-Type: application/json' -d'
{
  "query": {"exists": {"field": "source.geo"}},
  "size": 1
}' | jq -r '.hits.total.value')
if [ "$GEO_ENRICHED" -gt 0 ]; then
  echo "✅ GeoIP enrichment working"
else
  echo "⚠️  No GeoIP enrichment found (may be all internal IPs)"
fi

# Show sample processed log
echo "7. Sample processed log:"
curl -s "http://localhost:9200/security-logs-*/_search?size=1&sort=@timestamp:desc" | jq '.hits.hits[0]._source | {log_source: .log.source, event_type: .event.type, event_outcome: .event.outcome, source_ip: .source.ip, user: .user.name, severity: .event.severity}'

echo "=== Validation Complete ==="

