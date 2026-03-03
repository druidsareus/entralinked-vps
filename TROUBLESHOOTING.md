# Troubleshooting Guide

Common issues and solutions for Entralinked VPS deployment.

## Connection Errors

### Error 52210 (DNS Resolution Failed)

**Symptoms:** DS shows error 52210 when trying to connect

**Causes:**
1. Wrong IP in `hostName` configuration
2. DNS port 53 not open
3. DNS not responding

**Solutions:**

1. Verify DNS server is listening:
```bash
ss -tlnp | grep :53
# Should show: LISTEN 0.0.0.0:53
```

2. Check config.json:
```bash
cat /opt/entralinked/config.json | grep hostName
# Should show: "hostName": "YOUR-VPS-IP"
```

3. Update if needed:
```bash
nano /opt/entralinked/config.json
# Change hostName to your VPS public IP
systemctl restart entralinked
```

4. Test DNS externally:
```bash
dig @your-vps-ip google.com +short
# Should return: your-vps-ip
```

5. Check firewall:
```bash
# Ensure port 53 is open
sudo ufw allow 53/udp
# Or with iptables
sudo iptables -A INPUT -p udp --dport 53 -j ACCEPT
```

### Error 61020 (Server Error)

**Symptoms:** DS shows error 61020 after DNS connects

**Causes:**
1. Player/user data folders missing
2. Service crashed or restarted
3. Ports 80/443 not open

**Solutions:**

1. Verify data folders exist:
```bash
ls -la /opt/entralinked/players
ls -la /opt/entralinked/users
```

2. If missing, copy from your local machine:
```bash
scp -r ~/entralinked/players root@your-vps-ip:/opt/entralinked/
scp -r ~/entralinked/users root@your-vps-ip:/opt/entralinked/
```

3. Restart service:
```bash
systemctl restart entralinked
```

4. Check service status:
```bash
systemctl status entralinked
journalctl -u entralinked -n 20
```

5. Verify ports are open:
```bash
ss -tlnp | grep java
# Should show ports 80, 443, 29900, 53
```

## Service Issues

### Service Won't Start

**Check logs:**
```bash
journalctl -u entralinked -n 50 --no-pager
```

**Common errors:**

#### "Address already in use: bind"
Port is already in use by another process.

```bash
# Find what's using the port
lsof -i :80
lsof -i :443
lsof -i :29900
lsof -i :53

# Kill the process
kill -9 <PID>

# Restart Entralinked
systemctl restart entralinked
```

#### "java: command not found"
Java is not installed or not in PATH.

```bash
# Install Java 21
apt-get install -y openjdk-21-jdk-headless

# Verify
java -version

# Restart service
systemctl restart entralinked
```

#### "entralinked.jar: No such file or directory"
JAR file not built or in wrong location.

```bash
# Check if JAR exists
ls -la /opt/entralinked/build/libs/entralinked.jar

# If not, rebuild
cd /opt/entralinked
./gradlew dist

# Check again
ls -la build/libs/entralinked.jar

# Restart
systemctl restart entralinked
```

### Service Keeps Crashing

```bash
# Check logs for errors
journalctl -u entralinked -f

# Common causes:
# - Out of memory: increase Xmx in systemd service
# - Missing data: ensure players/users folders exist
# - Port conflict: ensure ports are free
```

**Increase memory:**
```bash
nano /etc/systemd/system/entralinked.service
# Change: -Xmx1g to -Xmx2g
systemctl daemon-reload
systemctl restart entralinked
```

## Network Issues

### Can't Reach Dashboard

```bash
# Local test
curl http://localhost/

# Remote test
curl http://your-vps-ip/

# Check if HTTP server is running
ss -tlnp | grep :80
```

**If port 80 is not listening:**
1. Check if service is running: `systemctl status entralinked`
2. Check logs: `journalctl -u entralinked -n 20`
3. Restart: `systemctl restart entralinked`

### High Memory Usage

```bash
# Check memory
ps aux | grep entralinked
docker stats (if using Docker)

# Current limit is 1GB (-Xmx1g)
# Increase if needed in /etc/systemd/system/entralinked.service
```

### High CPU Usage

Unusual CPU usage usually indicates a problem:

```bash
# Check what's happening
journalctl -u entralinked -f

# Kill and restart
systemctl restart entralinked

# Monitor
top -p $(pgrep -f entralinked.jar)
```

## Data Issues

### Missing Player Data

```bash
# Check what's in the folder
ls -la /opt/entralinked/players

# If empty, copy from local:
scp -r ~/entralinked/players/* root@your-vps-ip:/opt/entralinked/players/

# Verify
ssh root@your-vps-ip ls -la /opt/entralinked/players
```

### Corrupted Player Data

```bash
# Backup current
cp -r /opt/entralinked/players /opt/entralinked/players.bak

# Restore from backup if available
./scripts/restore.sh

# Or manually restore from local
scp -r ~/entralinked/players.bak/* root@your-vps-ip:/opt/entralinked/players/
```

### .DS_Store Error on Startup

```
Could not migrate player data .DS_Store
```

This is harmless - just a macOS system file. It's automatically ignored.

## Docker Issues

### Container Won't Start

```bash
docker-compose logs entralinked
```

**Common issues:**
1. Port already in use: Stop other containers
2. Volume permissions: Ensure data folders have correct permissions
3. Memory: Increase Docker memory allocation

### Mounting Player Data in Docker

```bash
# Update docker-compose.yml volumes
volumes:
  - ./players:/opt/entralinked/players
  - ./users:/opt/entralinked/users
```

## Performance Issues

### Slow Dashboard Loading

```bash
# Check network latency
ping your-vps-ip

# Check server resources
ssh root@your-vps-ip free -h
ssh root@your-vps-ip df -h
```

### High Bandwidth Usage

DNS queries and GameSpy protocol use minimal bandwidth. If high:

```bash
# Check what's connecting
netstat -an | grep ESTABLISHED | wc -l

# Check DNS queries
journalctl -u entralinked | grep DNS
```

## System Issues

### Disk Space Low

```bash
# Check disk usage
df -h

# Clean up
apt-get clean
docker system prune -a

# Remove old logs
journalctl --vacuum=30d
```

### Out of Memory

```bash
# Check available memory
free -h

# Increase swap
fallocate -l 4G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
```

## Getting Help

### Collect Debug Information

When asking for help, provide:

```bash
# System info
uname -a
cat /etc/os-release

# Java version
java -version

# Service status
systemctl status entralinked

# Recent logs
journalctl -u entralinked -n 50

# Ports
ss -tlnp | grep java

# Network
ip addr show
```

### Report Issues

1. Check this guide first
2. Check Entralinked repository: https://github.com/kuroppoi/entralinked/issues
3. Open issue on this repo with:
   - Error message
   - System info (above)
   - Steps to reproduce
   - Expected vs actual behavior

---

**Still having issues?** Open a GitHub issue with debug information above.
