
#!/bin/bash

set -euxo pipefail

# Update Amazon Linux
dnf update -y

# Install Docker
dnf install -y docker

# Start Docker
systemctl enable docker
systemctl start docker

# Create Jenkins build directory
mkdir -p /opt/jenkins

cd /opt/jenkins

# Create custom Jenkins Dockerfile
cat > Dockerfile <<'EOF'
FROM jenkins/jenkins:lts-jdk21

USER root

RUN apt-get update && \
    apt-get install -y docker.io awscli git curl && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

USER root
EOF

# Build custom Jenkins image
docker build -t custom-jenkins:latest .

# Create persistent Jenkins volume
docker volume create jenkins_home

# Start Jenkins
docker run -d \
  --name jenkins \
  --restart unless-stopped \
  -p 8080:8080 \
  -v jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  --user root \
  custom-jenkins:latest