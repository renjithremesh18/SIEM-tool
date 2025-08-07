#!/bin/bash

echo "=== AutoSentry Production Health Check ==="

echo "1. Cluster Health:"
curl -s "http://localhost:9200/_cluster/health?pretty" | jq '{
  status: .status,
  nodes: .number_of_nodes,
  data_nodes: .number_of_data_nodes,
  active_shards: .active_shards,
  relocating_shards: .relocating_shards,
  unassigned_shards: .unassigned_shards
}'

echo -e "\n2. Node Status:"
curl -s "http://localhost:9200/_cat/nodes?v&h=name,role,cpu,ram.percent,heap.percent,disk.used_percent"

echo -e "\n3. Index Health:"
curl -s "http://localhost:9200/_cat/indices/security-*?v&h=index,health,status,docs.count,store.size&s=index"

echo -e "\n4. Recent Security Events (Last Hour):"
curl -s "http://localhost:9200/security-logs-*/_search" \
  -H 'Content-Type: application/json' \
  -d '{
    "size": 0,
    "query": {"range": {"@timestamp": {"gte": "now-1h"}}},
    "aggs": {
      "events_total": {"value_count": {"field": "event_type"}},
      "threat_levels": {"terms": {"field": "threat_score.level.keyword"}},
      "countries": {"terms": {"field": "geo.country_name.keyword", "size": 3}}
    }
  }' | jq '{
    total_events: .aggregations.events_total.value,
    threat_levels: .aggregations.threat_levels.buckets,
    top_countries: .aggregations.countries.buckets
  }'

echo -e "\n5. Container Status:"
docker-compose -f docker-compose-production.yml ps

echo -e "\n6. System Resources:"
echo "Memory Usage:"
free -h
echo "Disk Usage:"
df -h
echo "CPU Load:"
uptime

echo -e "\nHealth check complete!"
