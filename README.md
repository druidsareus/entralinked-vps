# Entralinked VPS Deployment

A production-ready deployment of [Entralinked](https://github.com/kuroppoi/entralinked) - a Nintendo DS Game Sync emulator - to a Linux VPS.

**Status:** ✅ Tested and working on Debian 13 with Hostinger VPS

## What is Entralinked?

Entralinked is a standalone emulator for Pokemon Black/White and Black 2/White 2 Game Sync service. It allows you to:

- Download Pokémon, Items, C-Gear skins, Pokédex skins
- Sync your save file with Game Sync
- Use Memory Link to transfer Pokémon between games
- Access all Game Sync features without official servers

## Quick Start

### Prerequisites

- Linux VPS (Debian/Ubuntu tested)
- SSH access
- Java 21+ installed
- 2GB RAM minimum
- Port access: 53 (DNS), 80 (HTTP), 443 (HTTPS), 29900 (GameSpy)

### Deployment (5 minutes)

1. **SSH into your VPS:**
   ```bash
   ssh root@your-vps-ip
   ```

2. **Clone this repository:**
   ```bash
   cd /opt
   git clone https://github.com/yourusername/entralinked-vps-deploy.git
   cd entralinked-vps-deploy
   ```

3. **Run the deployment script:**
   ```bash
   chmod +x scripts/deploy.sh
   ./scripts/deploy.sh
   ```

4. **Update the configuration:**
   ```bash
   nano config/entralinked/config.json
   # Set hostName to your VPS public IP
   ```

5. **Start the service:**
   ```bash
   systemctl start entralinked
   systemctl status entralinked
   ```

6. **Configure your Nintendo DS:**
   - Go to System Settings → Internet Settings → DNS
   - Set Primary DNS to your VPS public IP
   - Test connection in Game Sync

## File Structure

```
entralinked-vps-deploy/
├── README.md                          # This file
├── DEPLOYMENT.md                      # Detailed deployment guide
├── TROUBLESHOOTING.md                 # Common issues and fixes
├── scripts/
│   ├── deploy.sh                      # Automated deployment script
│   ├── backup.sh                      # Backup player/user data
│   └── restore.sh                     # Restore from backup
├── systemd/
│   └── entralinked.service            # Systemd service unit
├── config/
│   ├── entralinked/
│   │   └── config.json                # Entralinked configuration
│   └── examples/
│       └── config.json.example        # Configuration template
├── docker/
│   ├── Dockerfile                     # Docker container build
│   └── docker-compose.yml             # Docker Compose setup
└── docs/
    ├── ARCHITECTURE.md                # System architecture
    ├── SETUP_DS.md                    # Nintendo DS setup guide
    ├── MANAGEMENT.md                  # Service management commands
    └── ERRORS.md                      # Error codes and solutions
```

## Configuration

### config.json

The main configuration file located at `/opt/entralinked/config.json`:

```json
{
  "hostName": "your-vps-ip-address",
  "clearPlayerDreamInfoOnWake": true,
  "allowOverwritingPlayerDreamInfo": false,
  "allowPlayerGameVersionMismatch": false,
  "allowWfcRegistrationThroughLogin": true
}
```

**Important:** Set `hostName` to your VPS public IP address. This is what gets advertised to your DS.

### Adding Player Data

Copy your player and user data folders to `/opt/entralinked/`:

```bash
# On your local machine:
scp -r ~/your-entralinked/players root@your-vps-ip:/opt/entralinked/
scp -r ~/your-entralinked/users root@your-vps-ip:/opt/entralinked/

# Then restart:
ssh root@your-vps-ip systemctl restart entralinked
```

## Management

### Check Service Status
```bash
systemctl status entralinked
```

### View Logs
```bash
journalctl -u entralinked -f
```

### Restart Service
```bash
systemctl restart entralinked
```

### Stop Service
```bash
systemctl stop entralinked
```

### Backup Data
```bash
./scripts/backup.sh
```

## Ports

| Port | Protocol | Service | Purpose |
|------|----------|---------|---------|
| 53 | UDP | DNS | DS DNS resolution |
| 80 | TCP | HTTP | Web dashboard & API |
| 443 | TCP | HTTPS | Secure connections |
| 29900 | UDP | GameSpy | DS connectivity |

## Troubleshooting

### Error 52210 (DNS)
- Ensure DNS port 53 is open
- Verify `hostName` in config.json is set to public VPS IP
- Check: `dig @your-vps-ip google.com`

### Error 61020 (Server Error)
- Ensure player/user data folders exist in `/opt/entralinked/`
- Check permissions: `ls -la /opt/entralinked/players /opt/entralinked/users`
- Restart service: `systemctl restart entralinked`

### Port Already in Use
```bash
# Check what's using the port
lsof -i :80
lsof -i :443

# Kill if needed
kill -9 <PID>
```

### Service Won't Start
```bash
# Check systemd logs
journalctl -u entralinked -n 50

# Verify Java is installed
java -version

# Verify JAR exists
ls -la /opt/entralinked/build/libs/entralinked.jar
```

## Docker Deployment

For containerized deployment:

```bash
docker-compose up -d
```

See `docker/docker-compose.yml` for configuration.

## Performance

- **Memory Usage:** 150-200 MB
- **Startup Time:** ~1.7 seconds
- **CPU Usage:** Minimal when idle
- **Disk Space:** ~100 MB for application + variable for player data

## System Requirements

- **OS:** Debian 12+, Ubuntu 22.04+
- **Java:** OpenJDK 21+ or Temurin 21+
- **RAM:** 2GB minimum, 4GB recommended
- **Disk:** 10GB minimum
- **Network:** Public IP with open ports 53, 80, 443, 29900

## Security Considerations

1. **Firewall:** Restrict access to only needed ports
2. **Backups:** Regularly backup `/opt/entralinked/players` and `/opt/entralinked/users`
3. **SSL Certificates:** Configure valid HTTPS certificates for production
4. **Updates:** Keep Java and system packages updated
5. **Access Control:** Restrict SSH access to authorized IPs only

## Network Setup

### Behind a Firewall/NAT
If your VPS is behind a firewall:
1. Set `hostName` to your public-facing IP
2. Configure port forwarding: 53, 80, 443, 29900 → VPS internal IP
3. Test with: `dig @your-public-ip google.com`

### IPv6
Entralinked primarily uses IPv4. To ensure IPv4 is used:
```bash
# In systemd service: -Djava.net.preferIPv4Stack=true
```

## Support & References

- **Entralinked GitHub:** https://github.com/kuroppoi/entralinked
- **Entralinked Wiki:** https://github.com/kuroppoi/entralinked/wiki
- **Pokémon Game Sync Info:** https://bulbapedia.bulbagarden.net/wiki/Pokémon_Global_Link

## License

This deployment configuration is provided as-is. Entralinked itself is licensed under the MIT License. See `LICENSE.md` for details.

## Contributing

To contribute improvements:

1. Fork this repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Commit changes: `git commit -m "Add your feature"`
4. Push to branch: `git push origin feature/your-feature`
5. Open a Pull Request

## Changelog

### v1.0.0 (2026-03-03)
- Initial deployment guide and scripts
- Tested on Debian 13 with Hostinger VPS
- Systemd service configuration
- Docker support
- Backup/restore scripts
- Comprehensive documentation

## Support

For issues with:
- **Deployment/Setup:** Open an issue on this repository
- **Entralinked bugs:** See https://github.com/kuroppoi/entralinked/issues
- **Game Sync issues:** Consult the Entralinked wiki

---

**Ready to deploy?** Start with `DEPLOYMENT.md` for step-by-step instructions.
