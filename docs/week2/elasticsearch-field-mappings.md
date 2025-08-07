# Elasticsearch Field Mappings Specification

## Mapping Strategy
- **keyword**: Exact match searching, aggregations, sorting
- **text**: Full-text search, analyzed content
- **ip**: IP address validation and CIDR matching
- **date**: Timestamp parsing and range queries
- **long/integer**: Numeric operations and range queries
- **geo_point**: Geographic queries and visualization
- **object**: Nested structured data

## Core Mappings

### Temporal Field
{
"@timestamp": {"type": "date"},
"event": {
"properties": {
"ingested": {"type": "date"},
"created": {"type": "date"}
}
}
}

### Source and Classification
{
"log": {
"properties": {
"source": {"type": "keyword"},
"file": {
"properties": {
"path": {"type": "keyword"},
"offset": {"type": "long"}
}
}
}
},
"host": {
"properties": {
"hostname": {"type": "keyword"},
"ip": {"type": "ip"}
}
},
"service": {
"properties": {
"name": {"type": "keyword"},
"version": {"type": "keyword"}
}
},
"event": {
"properties": {
"category": {"type": "keyword"},
"type": {"type": "keyword"},
"action": {"type": "keyword"},
"outcome": {"type": "keyword"},
"severity": {"type": "keyword"}
}
}
}

### User and Network
{
"user": {
"properties": {
"name": {"type": "keyword"},
"id": {"type": "keyword"},
"domain": {"type": "keyword"},
"roles": {"type": "keyword"}
}
},
"source": {
"properties": {
"ip": {"type": "ip"},
"port": {"type": "integer"},
"geo": {"type": "geo_point"}
}
},
"destination": {
"properties": {
"ip": {"type": "ip"},
"port": {"type": "integer"}
}
}
}

### HTTP and Security
{
"http": {
"properties": {
"request": {
"properties": {
"method": {"type": "keyword"},
"uri": {"type": "keyword"},
"referrer": {"type": "text"}
}
},
"response": {
"properties": {
"status_code": {"type": "integer"},
"bytes": {"type": "long"}
}
}
}
},
"user_agent": {
"properties": {
"original": {
"type": "text",
"fields": {
"keyword": {"type": "keyword"}
}
}
}
},
"threat": {
"properties": {
"indicator": {
"properties": {
"type": {"type": "keyword"},
"value": {"type": "keyword"}
}
}
}
},
"risk": {
"properties": {
"score": {"type": "float"},
"level": {"type": "keyword"}
}
}
}
EOF
