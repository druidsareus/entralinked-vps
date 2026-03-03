#!/bin/bash
# Entralinked VPS Deployment Script
# Automated setup of Entralinked on a Linux VPS

set -e

echo "=================================================="
echo "Entralinked VPS Deployment Script"
echo "=================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running as root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}This script must be run as root${NC}"
   exit 1
fi

echo -e "${YELLOW}[1/8]${NC} Updating system..."
apt-get update > /dev/null 2>&1
apt-get upgrade -y > /dev/null 2>&1

echo -e "${YELLOW}[2/8]${NC} Installing Java 21..."
apt-get install -y openjdk-21-jdk-headless > /dev/null 2>&1
java -version

echo -e "${YELLOW}[3/8]${NC} Installing dependencies..."
apt-get install -y git curl wget net-tools > /dev/null 2>&1

echo -e "${YELLOW}[4/8]${NC} Disabling Docker (to prevent IP detection issues)..."
systemctl disable docker docker.socket > /dev/null 2>&1 || true
systemctl stop docker docker.socket > /dev/null 2>&1 || true

echo -e "${YELLOW}[5/8]${NC} Creating Entralinked directory..."
mkdir -p /opt/entralinked
cd /opt/entralinked

if [ ! -d ".git" ]; then
    echo -e "${YELLOW}[5/8]${NC} Cloning Entralinked repository..."
    cd /opt
    git clone --recurse-submodules https://github.com/kuroppoi/entralinked.git entralinked
    cd entralinked
fi

echo -e "${YELLOW}[6/8]${NC} Building Entralinked..."
chmod +x gradlew
./gradlew dist --no-daemon > /dev/null 2>&1

echo -e "${YELLOW}[7/8]${NC} Setting up systemd service..."

read -p "Enter your VPS public IP address: " VPS_IP

# Create config.json
cat > /opt/entralinked/config.json << EOF
{
  "hostName": "$VPS_IP",
  "clearPlayerDreamInfoOnWake": true,
  "allowOverwritingPlayerDreamInfo": false,
  "allowPlayerGameVersionMismatch": false,
  "allowWfcRegistrationThroughLogin": true
}
EOF

echo "✓ Created config.json with IP: $VPS_IP"

# Create systemd service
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

systemctl daemon-reload

echo -e "${YELLOW}[8/8]${NC} Starting Entralinked service..."
systemctl enable entralinked.service
systemctl start entralinked

# Wait for startup
sleep 3

# Check status
if systemctl is-active --quiet entralinked; then
    echo -e "${GREEN}✓ Service started successfully${NC}"
else
    echo -e "${RED}✗ Service failed to start${NC}"
    journalctl -u entralinked -n 20
    exit 1
fi

echo ""
echo "=================================================="
echo -e "${GREEN}Deployment Complete!${NC}"
echo "=================================================="
echo ""
echo "Service Status:"
systemctl status entralinked --no-pager | head -10
echo ""
echo "Listening Ports:"
ss -tlnp | grep java || echo "Checking ports..."
echo ""
echo "Next Steps:"
echo "1. Copy your player and user data:"
echo "   scp -r ~/entralinked/players root@$VPS_IP:/opt/entralinked/"
echo "   scp -r ~/entralinked/users root@$VPS_IP:/opt/entralinked/"
echo ""
echo "2. Restart the service:"
echo "   systemctl restart entralinked"
echo ""
echo "3. Configure your Nintendo DS:"
echo "   DNS Primary: $VPS_IP"
echo "   DNS Secondary: 8.8.8.8"
echo ""
echo "4. Access the web dashboard:"
echo "   http://$VPS_IP/dashboard/profile.html"
echo ""
echo "For help, see DEPLOYMENT.md or TROUBLESHOOTING.md"
echo "=================================================="
