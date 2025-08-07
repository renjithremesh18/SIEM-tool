#!/bin/bash

echo "=== Generating Day 4 Advanced Detection Test Data ==="

# Clear existing logs
docker exec ubuntu-logs bash -c 'echo "" > /var/log/auth.log'
docker exec ubuntu-logs bash -c 'echo "" > /var/log/nginx/access.log'

# SSH Attack Scenarios
echo "Generating SSH attack patterns..."
docker exec ubuntu-logs bash -c 'cat >> /var/log/auth.log << EOF
$(date "+%b %d %H:%M:%S") ubuntu sshd[8001]: Failed password for admin from 185.220.101.50 port 45123 ssh2
$(date "+%b %d %H:%M:%S") ubuntu sshd[8002]: Failed password for root from 185.220.101.50 port 45124 ssh2
$(date "+%b %d %H:%M:%S") ubuntu sshd[8003]: Invalid user hacker from 91.198.174.192 port 33445 ssh2
$(date "+%b %d %H:%M:%S") ubuntu sshd[8004]: Invalid user exploit from 103.41.124.76 port 22334 ssh2
$(date "+%b %d %H:%M:%S") ubuntu sshd[8005]: Failed password for oracle from 46.229.168.151 port 54321 ssh2
$(date "+%b %d %H:%M:%S") ubuntu sshd[8006]: Accepted password for testuser from 127.0.0.1 port 12345 ssh2
$(date "+%b %d %H:%M:%S") ubuntu sshd[8007]: Failed password for admin from 8.8.8.8 port 33333 ssh2
EOF'

# Web Attack Scenarios  
echo "Generating web attack patterns..."
docker exec ubuntu-logs bash -c 'cat >> /var/log/nginx/access.log << EOF
185.220.101.50 - - [$(date "+%d/%b/%Y:%H:%M:%S %z")] "GET /../../etc/passwd HTTP/1.1" 404 169 "-" "AttackBot/1.0"
91.198.174.192 - - [$(date "+%d/%b/%Y:%H:%M:%S %z")] "GET /admin.php?id=1 UNION SELECT * FROM users-- HTTP/1.1" 200 1234 "-" "SQLMap/1.0"
103.41.124.76 - - [$(date "+%d/%b/%Y:%H:%M:%S %z")] "GET /login.php HTTP/1.1" 200 500 "-" "Nikto/2.1"
46.229.168.151 - - [$(date "+%d/%b/%Y:%H:%M:%S %z")] "POST /upload.php HTTP/1.1" 403 169 "-" "Mozilla/5.0 (compatible; scanner)"
127.0.0.1 - - [$(date "+%d/%b/%Y:%H:%M:%S %z")] "GET / HTTP/1.1" 200 612 "-" "Mozilla/5.0 (Windows NT 10.0)"
8.8.8.8 - - [$(date "+%d/%b/%Y:%H:%M:%S %z")] "GET /app/config.php HTTP/1.1" 404 169 "-" "curl/7.68.0"
194.147.78.12 - - [$(date "+%d/%b/%Y:%H:%M:%S %z")] "GET /admin/ HTTP/1.1" 401 169 "-" "Mozilla/5.0"
EOF'

echo "Test data generated. Waiting for processing..."
sleep 25

echo "=== Day 4 Advanced Detection Results ==="
