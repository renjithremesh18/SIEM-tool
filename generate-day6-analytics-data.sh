#!/bin/bash

echo "=== Generating Rich Analytics Test Data ==="

# Simulate coordinated attack campaign from multiple countries
echo "1. Generating coordinated attack campaign..."
countries=("185.220.101.50" "91.198.174.192" "103.41.124.76" "46.229.168.151" "194.147.78.12")
users=("admin" "root" "oracle" "postgres" "jenkins" "gitlab" "docker")

for i in {1..200}; do
    country_ip=${countries[$((RANDOM % ${#countries[@]}))]}
    target_user=${users[$((RANDOM % ${#users[@]}))]}
    port=$((45000 + RANDOM % 1000))
    
    # 80% failed attempts, 20% successful
    if [ $((RANDOM % 10)) -lt 8 ]; then
        attack_type="Failed password"
        event_type="failed_login"
    else
        attack_type="Accepted password"
        event_type="successful_login"
    fi
    
    docker exec ubuntu-logs bash -c "echo \"$(date '+%b %d %H:%M:%S') ubuntu sshd[${i}01]: ${attack_type} for ${target_user} from ${country_ip} port ${port} ssh2\" >> /var/log/auth.log"
    
    # Add some invalid user attempts
    if [ $((RANDOM % 5)) -eq 0 ]; then
        fake_user="hacker${i}"
        docker exec ubuntu-logs bash -c "echo \"$(date '+%b %d %H:%M:%S') ubuntu sshd[${i}02]: Invalid user ${fake_user} from ${country_ip} port ${port}\" >> /var/log/auth.log"
    fi
    
    # Simulate time progression
    if [ $((i % 20)) -eq 0 ]; then
        echo "Generated $i attack events..."
        sleep 1
    fi
done

echo "2. Generating privilege escalation patterns..."
# Simulate privilege escalation attempts
for i in {1..50}; do
    docker exec ubuntu-logs bash -c "echo \"$(date '+%b %d %H:%M:%S') ubuntu sudo[${i}50]: Failed password for admin from 127.0.0.1 port 22 ssh2\" >> /var/log/auth.log"
done

echo "3. Generating geographic diversity..."
# Add some legitimate traffic from trusted locations
trusted_ips=("127.0.0.1" "192.168.1.100" "10.0.0.50")
for i in {1..30}; do
    trusted_ip=${trusted_ips[$((RANDOM % ${#trusted_ips[@]}))]}
    docker exec ubuntu-logs bash -c "echo \"$(date '+%b %d %H:%M:%S') ubuntu sshd[${i}99]: Accepted password for testuser from ${trusted_ip} port 22 ssh2\" >> /var/log/auth.log"
done

echo "4. Generating time-based patterns..."
# Simulate after-hours attacks (higher risk)
current_hour=$(date +%H)
if [ $current_hour -ge 18 ] || [ $current_hour -le 6 ]; then
    echo "Adding after-hours attack simulation..."
    for i in {1..40}; do
        docker exec ubuntu-logs bash -c "echo \"$(date '+%b %d %H:%M:%S') ubuntu sshd[${i}00]: Failed password for root from 185.220.101.50 port 45678 ssh2\" >> /var/log/auth.log"
    done
fi

echo "Analytics test data generation completed!"
echo "Generated ~300+ security events for comprehensive analytics testing"
echo "Waiting for Logstash processing..."
sleep 45
