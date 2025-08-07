#!/bin/bash

echo "=== Elasticsearch Performance Monitoring ==="

echo "1. Cluster Health:"
curl -s "http://localhost:9200/_cluster/health?pretty"

echo -e "\n2. Index Statistics:"
curl -s "http://localhost:9200/_cat/indices/security-*?v&h=index,docs.count,store.size,health&s=index"

echo -e "\n3. ILM Policy Status:"
curl -s "http://localhost:9200/_ilm/explain/security-logs-*?pretty"

echo -e "\n4. Node Stats:"
curl -s "http://localhost:9200/_nodes/stats/indices?pretty" | jq '.nodes[].indices.store'

echo -e "\n5. Recent Query Performance:"
curl -s "http://localhost:9200/_nodes/stats/indices?pretty" | jq '.nodes[].indices.search'

echo -e "\n6. Memory Usage:"
curl -s "http://localhost:9200/_cat/nodes?v&h=name,heap.percent,ram.percent,cpu"
