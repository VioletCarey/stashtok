# StashTok - One-Line Installation Commands

## Quick Install from GitHub

### Method 1: Interactive Installation (Recommended)
```bash
git clone https://github.com/YOUR_USERNAME/stashtok.git && cd stashtok && chmod +x install.sh && ./install.sh
```

### Method 2: Manual with Fresh Stash
```bash
git clone https://github.com/YOUR_USERNAME/stashtok.git && cd stashtok && mkdir -p stash/{data,metadata,cache,generated,config} && docker-compose up -d
```

### Method 3: Connect to Existing Stash
```bash
git clone https://github.com/YOUR_USERNAME/stashtok.git && cd stashtok && docker-compose -f docker-compose.github.yml up -d
```

## Update Existing Installation
```bash
cd stashtok && git pull && docker-compose up -d --build
```

## Uninstall
```bash
cd stashtok && docker-compose down -v && cd .. && rm -rf stashtok
```

---

## Installation Steps Explained

### Step 1: Clone Repository
```bash
git clone https://github.com/YOUR_USERNAME/stashtok.git
cd stashtok
```

### Step 2: Choose Your Setup

#### Option A: Use Installation Script (Easiest)
```bash
chmod +x install.sh
./install.sh
```
The script will guide you through setup interactively.

#### Option B: Fresh Install (StashTok + Stash)
```bash
# Create directories
mkdir -p stash/{data,metadata,cache,generated,config}

# Edit docker-compose.yml to add your media paths
nano docker-compose.yml

# Start services
docker-compose up -d
```

#### Option C: Connect to Existing Stash
```bash
# Edit configuration
nano docker-compose.github.yml

# Update STASH_URL to your Stash instance
# Example: STASH_URL=http://192.168.1.100:9999

# Start StashTok
docker-compose -f docker-compose.github.yml up -d
```

### Step 3: Access the App
- **StashTok**: http://localhost:3000
- **Stash** (if fresh install): http://localhost:9999

---

## Quick Configuration Examples

### Example 1: Stash on Same Server
```bash
git clone https://github.com/YOUR_USERNAME/stashtok.git
cd stashtok
cat > docker-compose.yml << 'EOF'
version: '3.8'
services:
  stashtok:
    build: .
    ports:
      - "3000:3000"
    environment:
      - STASH_URL=http://localhost:9999
    network_mode: host
EOF
docker-compose up -d
```

### Example 2: Stash on Different Server
```bash
git clone https://github.com/YOUR_USERNAME/stashtok.git
cd stashtok
cat > docker-compose.yml << 'EOF'
version: '3.8'
services:
  stashtok:
    build: .
    ports:
      - "3000:3000"
    environment:
      - STASH_URL=http://192.168.1.50:9999
      - STASH_API_KEY=your-api-key-here
EOF
docker-compose up -d
```

### Example 3: Custom Port
```bash
git clone https://github.com/YOUR_USERNAME/stashtok.git
cd stashtok
sed -i 's/3000:3000/8080:3000/g' docker-compose.yml
docker-compose up -d
```

---

## Verification Commands

### Check if containers are running
```bash
docker-compose ps
```

### View logs
```bash
docker-compose logs -f stashtok
```

### Test API connection
```bash
curl http://localhost:3000/api/health
```

### Check Stash connection
```bash
curl http://localhost:3000/api/tags
```

---

## Troubleshooting One-Liners

### Rebuild containers
```bash
docker-compose down && docker-compose build --no-cache && docker-compose up -d
```

### View detailed logs
```bash
docker-compose logs -f --tail=100
```

### Restart everything
```bash
docker-compose restart
```

### Clean install (removes all data)
```bash
docker-compose down -v && rm -rf stash/ && git pull && docker-compose up -d --build
```

### Check Docker network connectivity
```bash
docker exec stashtok ping stash
```

### Access container shell
```bash
docker exec -it stashtok sh
```

---

## Environment Variables Quick Reference

Create `.env` file:
```bash
cat > .env << 'EOF'
STASH_URL=http://stash:9999
STASH_API_KEY=
PORT=3000
EOF
```

Then use in docker-compose:
```yaml
env_file:
  - .env
```

---

## Common Installation Patterns

### Pattern 1: Raspberry Pi / ARM Device
```bash
git clone https://github.com/YOUR_USERNAME/stashtok.git
cd stashtok
# Use ARM-compatible Node image
sed -i 's/node:18-alpine/node:18-alpine/g' Dockerfile
docker-compose up -d
```

### Pattern 2: Behind Reverse Proxy
```bash
git clone https://github.com/YOUR_USERNAME/stashtok.git
cd stashtok
# Only expose to localhost
sed -i 's/"3000:3000"/"127.0.0.1:3000:3000"/g' docker-compose.yml
docker-compose up -d
```

### Pattern 3: Multiple Stash Instances
Create multiple compose files:
```bash
# stashtok-1.yml for first instance
# stashtok-2.yml for second instance
docker-compose -f stashtok-1.yml up -d
docker-compose -f stashtok-2.yml up -d
```

---

## Post-Installation Checklist

- [ ] Clone repository
- [ ] Configure docker-compose.yml
- [ ] Create necessary directories (if fresh install)
- [ ] Start services
- [ ] Verify containers are running
- [ ] Test API endpoint
- [ ] Access web interface
- [ ] Configure Stash (if fresh install)
- [ ] Test video playback
- [ ] Set up automatic updates (optional)

---

## Automatic Updates Setup

### Using Watchtower
```bash
docker run -d \
  --name watchtower \
  -v /var/run/docker.sock:/var/run/docker.sock \
  containrrr/watchtower \
  --interval 86400 \
  stashtok
```

### Using Cron
```bash
# Add to crontab
0 3 * * * cd /path/to/stashtok && git pull && docker-compose up -d --build
```

---

**Replace `YOUR_USERNAME` with your actual GitHub username in all commands**
