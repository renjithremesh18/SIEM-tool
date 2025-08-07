#!/bin/bash

echo "=== Generating SSL Certificates for Production Security ==="

# Create certificates directory
mkdir -p config/certs

# Generate CA private key
openssl genrsa -out config/certs/ca-key.pem 4096

# Generate CA certificate
openssl req -new -x509 -sha256 -key config/certs/ca-key.pem -out config/certs/ca.pem \
    -days 3650 -subj "/C=US/ST=Security/L=Analytics/O=AutoSentry/CN=AutoSentry-CA"

# Generate Elasticsearch private key
openssl genrsa -out config/certs/es-key.pem 4096

# Generate Elasticsearch certificate signing request
openssl req -new -key config/certs/es-key.pem -out config/certs/es.csr \
    -subj "/C=US/ST=Security/L=Analytics/O=AutoSentry/CN=elasticsearch"

# Generate Elasticsearch certificate
openssl x509 -req -in config/certs/es.csr -CA config/certs/ca.pem \
    -CAkey config/certs/ca-key.pem -CAcreateserial -out config/certs/es.pem \
    -days 365 -sha256

# Generate Kibana private key
openssl genrsa -out config/certs/kibana-key.pem 4096

# Generate Kibana certificate signing request  
openssl req -new -key config/certs/kibana-key.pem -out config/certs/kibana.csr \
    -subj "/C=US/ST=Security/L=Analytics/O=AutoSentry/CN=kibana"

# Generate Kibana certificate
openssl x509 -req -in config/certs/kibana.csr -CA config/certs/ca.pem \
    -CAkey config/certs/ca-key.pem -CAcreateserial -out config/certs/kibana.pem \
    -days 365 -sha256

# Set proper permissions
chmod 600 config/certs/*-key.pem
chmod 644 config/certs/*.pem config/certs/*.csr

echo "SSL certificates generated successfully!"
ls -la config/certs/
