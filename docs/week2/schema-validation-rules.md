# Schema Validation Rules

## Required Fields (Every Log Entry Must Have)
1. `@timestamp` - Valid ISO 8601 timestamp
2. `log.source` - One of: ssh, nginx, windows, firewall, application
3. `event.category` - One of: authentication, network, web, process, file
4. `event.type` - Specific event type (varies by category)
5. `message` - Original log message

## Field Validation Rules

### IP Addresses
- Must be valid IPv4 or IPv6
- Private IPs: 10.x.x.x, 192.168.x.x, 172.16-31.x.x
- Reserved IPs: 127.x.x.x, 0.0.0.0, etc.

### Severity Levels
- Must be one of: critical, high, medium, low, info
- Default: info (if not specified)

### Event Categories and Types
**authentication:**
- login_attempt, logout, password_change, account_creation, account_deletion

**network:**
- connection_attempt, connection_established, connection_closed, packet_filtered

**web:**
- http_request, file_upload, file_download, error_response

**process:**
- process_start, process_stop, privilege_escalation

### User Names
- Cannot be empty if user.name field exists
- Should not contain special characters (log for investigation)
- Common service accounts: root, www-data, nginx, apache

### Timestamps
- Must be within reasonable range (not future, not too old)
- Should have timezone information
- Default to UTC if timezone missing

## Data Quality Checks
1. **Completeness**: Critical fields present
2. **Accuracy**: Field values match expected patterns
3. **Consistency**: Same field names across log sources
4. **Timeliness**: Events processed within reasonable time
5. **Uniqueness**: Duplicate detection for identical events
