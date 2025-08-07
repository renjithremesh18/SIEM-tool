#!/bin/bash

echo "=== AutoSentry Security Platform Backup ==="

BACKUP_DATE=$(date +"%Y%m%d-%H%M%S")
BACKUP_DIR="backups/autosentry-${BACKUP_DATE}"

# Create backup directory
mkdir -p ${BACKUP_DIR}

echo "1. Creating Elasticsearch snapshot..."
curl -X PUT "http://localhost:9200/_snapshot/security-logs-backup" \
  -H 'Content-Type: application/json' \
  -d '{
    "type": "fs",
    "settings": {
      "location": "/usr/share/elasticsearch/backups",
      "compress": true
    }
  }'

curl -X PUT "http://localhost:9200/_snapshot/security-logs-backup/snapshot-${BACKUP_DATE}" \
  -H 'Content-Type: application/json' \
  -d '{
    "indices": "security-logs-*,security-alerts-*",
    "ignore_unavailable": false,
    "include_global_state": true
  }'

echo "2. Backing up configuration files..."
cp -r config/ ${BACKUP_DIR}/
cp docker-compose-production.yml ${BACKUP_DIR}/
cp -r ubuntu-container/ ${BACKUP_DIR}/

echo "3. Exporting analytics queries..."
cp results/ ${BACKUP_DIR}/ -r 2>/dev/null || true

echo "4. Creating system state backup..."
docker-compose ps > ${BACKUP_DIR}/docker-services-state.txt
curl -s "http://localhost:9200/_cluster/health?pretty" > ${BACKUP_DIR}/cluster-health.json
curl -s "http://localhost:9200/_cat/indices?v" > ${BACKUP_DIR}/indices-status.txt

echo "5. Compressing backup..."
tar -czf "autosentry-backup-${BACKUP_DATE}.tar.gz" ${BACKUP_DIR}/

echo "Backup completed: autosentry-backup-${BACKUP_DATE}.tar.gz"
ls -lh autosentry-backup-${BACKUP_DATE}.tar.gz
