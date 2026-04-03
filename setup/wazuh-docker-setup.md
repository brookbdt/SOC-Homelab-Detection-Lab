# Wazuh Docker Deployment Guide

## Prerequisites

- macOS with Apple Silicon (M1/M2/M3)
- Docker Desktop installed (ARM version) with 6GB+ RAM allocated
- Git

## Deployment Steps

### 1. Clone the Wazuh Docker Repository

```bash
git clone https://github.com/wazuh/wazuh-docker.git -b v4.9.2 --depth=1
cd wazuh-docker/single-node
```

### 2. Generate SSL Certificates

```bash
docker compose -f generate-indexer-certs.yml run --rm generator
```

### 3. Start the Stack

```bash
docker compose up -d
```

Note: On Apple Silicon, you will see platform warnings about `linux/amd64` vs `linux/arm64`. These are warnings, not errors — Docker uses Rosetta 2 emulation and the containers work correctly.

### 4. Verify Containers

```bash
docker ps
```

You should see three containers running:
- `single-node-wazuh.indexer-1` (port 9200)
- `single-node-wazuh.manager-1` (ports 1514, 1515, 514, 55000)
- `single-node-wazuh.dashboard-1` (port 443)

### 5. Access the Dashboard

- URL: `https://localhost:443`
- Username: `admin`
- Password: `SecretPassword`

Your browser will warn about the self-signed SSL certificate — proceed through the warning.

## Management Commands

```bash
# Stop Wazuh
cd ~/wazuh-docker/single-node
docker compose down

# Start Wazuh
docker compose up -d

# View logs
docker logs single-node-wazuh.manager-1
docker logs single-node-wazuh.indexer-1

# Access manager shell (for editing rules)
docker exec -it single-node-wazuh.manager-1 bash

# Restart manager (after rule changes)
docker exec -it single-node-wazuh.manager-1 /var/ossec/bin/wazuh-control restart
```
