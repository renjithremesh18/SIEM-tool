#!/bin/bash

echo "=== Day 6: Advanced Security Analytics Testing ==="

# Function to run analytics query
run_analytics_query() {
    local query_name=$1
    local query_file=$2
    
    echo "Running $query_name..."
    curl -s "http://localhost:9200/security-logs-*/_search?pretty" \
        -H 'Content-Type: application/json' \
        -d "$(jq ".$query_name" $query_file)" > "results/day6-${query_name}-results.json"
    
    echo "✅ $query_name completed - saved to results/day6-${query_name}-results.json"
}

# Create results directory
mkdir -p results

echo "1. Threat Landscape Overview"
run_analytics_query "threat_landscape_overview" "config/day6-security-analytics.json"

echo -e "\n2. Behavioral Analysis" 
run_analytics_query "behavioral_analysis" "config/day6-security-analytics.json"

echo -e "\n3. Real-time Threat Monitoring"
run_analytics_query "real_time_threat_monitoring" "config/day6-security-analytics.json"

echo -e "\n4. Security KPIs"
run_analytics_query "security_kpis" "config/day6-realtime-metrics.json"

echo -e "\n5. Geographic Threat Heatmap"
run_analytics_query "geographic_threat_heatmap" "config/day6-realtime-metrics.json"

echo -e "\n6. MITRE Attack Matrix"
run_analytics_query "mitre_attack_matrix" "config/day6-realtime-metrics.json"

echo -e "\n7. Anomaly Detection"
run_analytics_query "unusual_login_patterns" "config/day6-anomaly-detection.json"

echo -e "\n=== Analytics Summary ==="

# Generate summary statistics
echo "Threat Level Distribution (Last 24h):"
curl -s "http://localhost:9200/security-logs-*/_search" \
    -H 'Content-Type: application/json' \
    -d '{
        "size": 0,
        "query": {"range": {"@timestamp": {"gte": "now-24h"}}},
        "aggs": {
            "threat_levels": {
                "terms": {"field": "threat_score.level.keyword"}
            }
        }
    }' | jq '.aggregations.threat_levels.buckets[] | "\(.key): \(.doc_count)"'

echo -e "\nTop Attack Countries (Last 24h):"
curl -s "http://localhost:9200/security-logs-*/_search" \
    -H 'Content-Type: application/json' \
    -d '{
        "size": 0,
        "query": {"range": {"@timestamp": {"gte": "now-24h"}}},
        "aggs": {
            "countries": {
                "terms": {"field": "geo.country_name.keyword", "size": 5}
            }
        }
    }' | jq '.aggregations.countries.buckets[] | "\(.key): \(.doc_count) attacks"'

echo -e "\nMITRE ATT&CK Techniques (Last 7d):"
curl -s "http://localhost:9200/security-logs-*/_search" \
    -H 'Content-Type: application/json' \
    -d '{
        "size": 0,
        "query": {"range": {"@timestamp": {"gte": "now-7d"}}},
        "aggs": {
            "techniques": {
                "terms": {"field": "mitre_attack.technique_id.keyword", "size": 5}
            }
        }
    }' | jq '.aggregations.techniques.buckets[] | "\(.key): \(.doc_count) incidents"'

echo -e "\nDay 6 Analytics Testing Complete! "
