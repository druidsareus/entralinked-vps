# Step-by-Step Deployment Guide

Complete guide to deploying Entralinked to a Linux VPS.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [VPS Setup](#vps-setup)
3. [Install Dependencies](#install-dependencies)
4. [Clone and Deploy](#clone-and-deploy)
5. [Configure](#configure)
6. [Add Player Data](#add-player-data)
7. [Test](#test)
8. [Nintendo DS Setup](#nintendo-ds-setup)

## Prerequisites

- VPS with public IP address
- SSH access to VPS as root
- Linux OS: Debian 12+, Ubuntu 22.04+, or similar
- 2GB RAM minimum
- 10GB disk space
- Ports accessible: 53, 80, 443, 29900

### VPS Providers Tested

- ✅ Hostinger
- ✅ DigitalOcean
- ✅ Linode
- ✅ Vultr
- ✅ AWS Lightsail

## VPS Setup

### 1. SSH into Your VPS

```bash
ssh root@your-vps-ip
# Or with SSH key:
ssh -i ~/.ssh/id_rsa root@your-vps-ip
```

### 2. Update System

```bash
apt-get update && apt-get upgrade -y
```

### 3. Disable Docker (if using Entralinked standalone)

Docker's bridge interface can interfere with IP detection:

```bash
systemctl disable docker docker.socket
systemctl stop docker docker.socket
```

## Install Dependencies

### Option A: Automated (Recommended)

```bash
cd /opt
git clone https://github.com/yourusername/entralinked-vps-deploy.git
cd entralinked-vps-deploy
chmod +x scripts/deploy.sh
./scripts/deploy.sh
```

### Option B: Manual Installation

#### Install Java 21

```bash
apt-get install -y openjdk-21-jdk-headless
java -version
```

#### Install Git

```bash
apt-get install -y git
```

#### Install Utilities

```bash
apt-get install -y curl wget net-tools
```

## Clone and Deploy

### 1. Create Installation Directory

```bash
mkdir -p /opt/entralinked
cd /opt/entralinked
```

### 2. Clone Original Entralinked Repository

```bash
cd /opt
git clone --recurse-submodules https://github.com/kuroppoi/entralinked.git
cd entralinked
```

### 3. Build Entralinked

```bash
chmod +x gradlew
./gradlew dist
```

**Build Output:**
```
BUILD SUCCESSFUL in Xs
entralinked.jar created at: build/libs/entralinked.jar
```

## Configure

### 1. Create config.json

```bash
cat > /opt/entralinked/config.json << 'EOF'
{
  "hostName": "YOUR-VPS-IP-ADDRESS",
  "clearPlayerDreamInfoOnWake": true,
  "allowOverwritingPlayerDreamInfo": false,
  "allowPlayerGameVersionMismatch": false,
  "allowWfcRegistrationThroughLogin": true
}
EOF
```

**Replace `YOUR-VPS-IP-ADDRESS` with your actual VPS public IP.**

Verify:
```bash
cat /opt/entralinked/config.json
```

### 2. Create Systemd Service

```bash
cat > /etc/systemd/system/entralinked.service << 'EOF'
[Unit]
Description=Entralinked Nintendo DS Game Sync Emulator
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/entralinked
ExecStart=/usr/lib/jvm/temurin-21-jdk-amd64/bin/java -Djava.awt.headless=true -Djava.net.preferIPv4Stack=true -Xmx1g -jar /opt/entralinked/build/libs/entralinked.jar disablegui
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF
```

### 3. Enable and Start Service

```bash
systemctl daemon-reload
systemctl enable entralinked.service
systemctl start entralinked
```

### 4. Verify Service

```bash
systemctl status entralinked
journalctl -u entralinked -n 20 --no-pager
```

**Expected output:**
```
GameSpy server listening @ port 29900
DNS server listening @ port 53
Startup complete!
Configure your DS to use the following DNS server: YOUR-VPS-IP
```

## Add Player Data

### 1. Prepare Local Data

On your local machine where you have Entralinked:

```bash
# Locate your players and users folders
ls ~/entralinked/players
ls ~/entralinked/users
```

### 2. Copy to VPS

```bash
# Copy players folder
scp -r ~/entralinked/players root@your-vps-ip:/opt/entralinked/

# Copy users folder
scp -r ~/entralinked/users root@your-vps-ip:/opt/entralinked/
```

### 3. Restart Service

```bash
ssh root@your-vps-ip systemctl restart entralinked
```

### 4. Verify Data Loaded

```bash
ssh root@your-vps-ip journalctl -u entralinked -n 10 | grep "Loaded"
```

**Expected output:**
```
Loaded 1 user(s)
Loaded 1 player(s)
```

## Test

### 1. Check Service Status

```bash
ssh root@your-vps-ip systemctl status entralinked
```

### 2. Check Ports

```bash
ssh root@your-vps-ip ss -tlnp | grep java
```

**Expected output:**
```
LISTEN 0 4096 0.0.0.0:29900 0.0.0.0:* users:(("java",pid=XXXX,fd=YY))
LISTEN 0 50   0.0.0.0:80    0.0.0.0:* users:(("java",pid=XXXX,fd=YY))
LISTEN 0 50   0.0.0.0:443   0.0.0.0:* users:(("java",pid=XXXX,fd=YY))
```

### 3. Test DNS

```bash
dig @your-vps-ip google.com +short
```

**Expected output:**
```
your-vps-ip
```

### 4. Test HTTP Dashboard

```bash
curl -I http://your-vps-ip/
```

**Expected output:**
```
HTTP/1.1 200 OK
```

## Nintendo DS Setup

### 1. Access Internet Settings

On your Nintendo DS:
- Settings → Internet Settings

### 2. Configure DNS

Select your Wi-Fi connection and edit it:
- **Primary DNS:** `your-vps-ip`
- **Secondary DNS:** `8.8.8.8`

### 3. Test Connection

In any game with Wi-Fi:
- Open Wi-Fi settings
- Test connection
- Should see "Connection successful"

### 4. Access Game Sync

In Pokemon Black/White or Black 2/White 2:
- Go to Dream Sync/Game Sync
- Should connect to your Entralinked server
- Dashboard available at: `http://your-vps-ip/dashboard/profile.html`

## Troubleshooting

### Service Won't Start

```bash
journalctl -u entralinked -n 50 --no-pager
```

Common issues:
- **Port already in use:** `lsof -i :80` or `lsof -i :443`
- **Java not installed:** `java -version`
- **JAR not found:** `ls -la /opt/entralinked/build/libs/entralinked.jar`

### DS Connection Issues

See `TROUBLESHOOTING.md` for detailed solutions.

## What's Next?

- ✅ Set up backups: `./scripts/backup.sh`
- ✅ Monitor logs: `journalctl -u entralinked -f`
- ✅ Configure firewall rules
- ✅ Set up HTTPS certificates
- ✅ Document your setup

## Support

For issues:
1. Check `TROUBLESHOOTING.md`
2. Review service logs: `journalctl -u entralinked`
3. Open an issue on GitHub
4. See Entralinked repository: https://github.com/kuroppoi/entralinked

---

**Deployment complete!** Your Entralinked server is ready to use.
