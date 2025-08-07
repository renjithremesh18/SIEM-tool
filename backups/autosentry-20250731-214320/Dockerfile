FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Install required packages
RUN apt-get update && apt-get install -y \
    openssh-server \
    nginx \
    rsyslog \
    curl \
    vim \
    && mkdir -p /var/run/sshd \
    && mkdir -p /var/log/nginx \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Generate SSH host keys
RUN ssh-keygen -A

# Configure SSH
RUN echo 'root:securepassword123' | chpasswd
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Create test user
RUN useradd -m -s /bin/bash testuser && echo 'testuser:testpass123' | chpasswd

# Configure nginx
RUN echo '<h1>Security Operations Platform - Log Source</h1>' > /var/www/html/index.html

# Pre-create all required log files
RUN touch /var/log/auth.log /var/log/nginx/access.log /var/log/nginx/error.log
RUN chmod 644 /var/log/auth.log /var/log/nginx/access.log /var/log/nginx/error.log

# Fix rsyslog configuration to prevent duplicate module loading and kernel log errors
RUN sed -i 's/^$ModLoad imklog/#$ModLoad imklog/' /etc/rsyslog.conf

# Create startup script that ensures proper service initialization
RUN echo '#!/bin/bash\n\
set -e\n\
\n\
# Ensure log files exist with proper permissions\n\
mkdir -p /var/log/nginx\n\
touch /var/log/auth.log /var/log/nginx/access.log /var/log/nginx/error.log\n\
chmod 644 /var/log/auth.log /var/log/nginx/access.log /var/log/nginx/error.log\n\
\n\
echo "Starting rsyslog..."\n\
rsyslogd\n\
\n\
echo "Starting SSH..."\n\
service ssh start\n\
\n\
echo "Testing nginx configuration..."\n\
nginx -t\n\
\n\
echo "Starting nginx..."\n\
service nginx start\n\
\n\
echo "All services started successfully"\n\
echo "SSH: ssh -p 2222 testuser@localhost (password: testpass123)"\n\
echo "Web: curl http://localhost:8080"\n\
echo "Monitoring logs..."\n\
\n\
exec tail -f /var/log/auth.log /var/log/nginx/access.log /var/log/nginx/error.log' > /start.sh

RUN chmod +x /start.sh

EXPOSE 22 80

CMD ["/start.sh"]

