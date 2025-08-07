#!/bin/bash

echo "=== Day 3: Schema Validation Testing ==="

# Test 1: Valid SSH Logs
docker exec ubuntu-logs bash -c 'cat >> /var/log/auth.log << EOF
$(date "+%b %d %H:%M:%S") ubuntu sshd[3001]: Failed password for admin from 8.8.8.8 port 22234 ssh2
$(date "+%b %d %H:%M:%S") ubuntu sshd[3002]: Invalid user hacker123 from 185.220.101.50 port 45123 ssh2
$(date "+%b %d %H:%M:%S") ubuntu sshd[3003]: Accepted password for testuser from 127.0.0.1 port 54321 ssh2
EOF'

# Test 2: Invalid Data (for validation testing)
docker exec ubuntu-logs bash -c 'cat >> /var/log/auth.log << EOF
$(date "+%b %d %H:%M:%S") ubuntu sshd[3004]: Failed password for sqlinjection from 999.999.999.999 port 99999 ssh2
$(date "+%b %d %H:%M:%S") ubuntu sshd[3005]: Accepted password for root from 192.168.1.100 port 12345 ssh2
EOF'

echo "Waiting for log processing..."
sleep 20

echo "=== Schema Validation Results ==="

# Check data quality scores
curl -s "http://localhost:9200/security-logs-*/_search?size=0" -H 'Content-Type: application/json' -d'
{
  "aggs": {
    "quality_grades": {
      "terms": {"field": "data_quality.grade"}
    },
    "avg_quality_score": {
      "avg": {"field": "data_quality.score"}
    }
  }
}' | jq '.aggregations'

echo "=== Risk Score Distribution ==="
curl -s "http://localhost:9200/security-logs-*/_search?size=0" -H 'Content-Type: application/json' -d'
{
  "aggs": {
    "risk_levels": {
      "terms": {"field": "risk.calculated_level"}
    }
  }
}' | jq '.aggregations'

echo "=== Sample Validated Records ==="
curl -s "http://localhost:9200/security-logs-*/_search?size=3" -H 'Content-Type: application/json' -d'
{
  "_source": [
    "user.name", "source.ip", "event.type", "risk.calculated_score", 
    "data_quality.grade", "temporal.business_hours", "attack_pattern.type"
  ],
  "sort": [{"@timestamp": {"order": "desc"}}]
}' | jq '.hits.hits[]._source'

