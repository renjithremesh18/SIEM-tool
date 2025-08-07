# Security Logs Unified Schema Design
**Week 2, Day 1 - Schema Foundation**

## Design Principles
1. **Consistency**: Same field names across all log sources
2. **Completeness**: Capture all security-relevant information
3. **Extensibility**: Easy to add new log sources later
4. **Performance**: Optimized for search and aggregation
5. **Standards Compliance**: Follow ECS (Elastic Common Schema) where possible

## Core Field Categories

### 1. Temporal Fields
- `@timestamp`: Primary event timestamp (ISO 8601 format)
- `event.ingested`: When log was processed by our system
- `event.created`: When original log was created (if different from @timestamp)

### 2. Source Identification
- `log.source`: System/service that generated the log (ssh, nginx, windows, firewall)
- `host.hostname`: Source hostname/server name
- `host.ip`: Source host IP address
- `service.name`: Specific service (sshd, nginx, apache)
- `service.version`: Service version if available

### 3. Event Classification
- `event.category`: High-level category (authentication, network, web, process)
- `event.type`: Specific event type (login_attempt, http_request, file_access)
- `event.action`: Action taken (allow, deny, create, delete, modify)
- `event.outcome`: Success, failure, unknown
- `event.severity`: critical, high, medium, low, info

### 4. User and Identity
- `user.name`: Username/account name
- `user.id`: User ID (UID on Unix, SID on Windows)
- `user.domain`: Domain/realm for the user
- `user.roles`: Array of user roles/groups
- `session.id`: Session identifier

### 5. Network Information
- `source.ip`: Source IP address
- `source.port`: Source port number
- `source.geo.*`: Geographic location of source IP
- `destination.ip`: Destination IP address  
- `destination.port`: Destination port number
- `network.protocol`: Protocol (tcp, udp, http, https)
- `network.transport`: Transport protocol (tcp, udp)

### 6. Process Information
- `process.name`: Process name
- `process.pid`: Process ID
- `process.ppid`: Parent process ID
- `process.command_line`: Full command line
- `process.executable`: Path to executable

### 7. Web-Specific Fields
- `http.request.method`: HTTP method (GET, POST, etc.)
- `http.request.uri`: Requested URI/path
- `http.response.status_code`: HTTP status code
- `http.response.bytes`: Response size in bytes
- `user_agent.original`: Full user agent string
- `http.request.referrer`: HTTP referer header

### 8. Security Context
- `threat.indicator.type`: Type of threat indicator (ip, domain, hash)
- `threat.indicator.value`: The actual indicator value
- `risk.score`: Numeric risk score (0-100)
- `risk.level`: Risk level (low, medium, high, critical)

### 9. Enrichment Fields
- `geo.location`: Geographic coordinates
- `geo.country_name`: Country name
- `geo.city_name`: City name
- `organization.name`: ISP/Organization name
- `dns.resolved_ip`: Resolved IP addresses
- `reputation.score`: IP/domain reputation score

### 10. Raw Data Preservation
- `message`: Original raw log message
- `log.file.path`: Path to source log file
- `log.offset`: Byte offset in log file

