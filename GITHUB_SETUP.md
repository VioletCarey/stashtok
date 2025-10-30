# GitHub Setup & Installation Guide

This guide walks you through uploading StashTok to GitHub and installing it on any server using docker-compose.

## Part 1: Upload to GitHub

### Step 1: Create a GitHub Repository

1. Go to [GitHub](https://github.com) and log in
2. Click the **"+"** icon in the top right, then **"New repository"**
3. Fill in the details:
   - **Repository name**: `stashtok` (or whatever you prefer)
   - **Description**: "TikTok-style web app for Stash content"
   - **Visibility**: Choose Public or Private
   - **Do NOT** check "Initialize with README" (we already have one)
4. Click **"Create repository"**

### Step 2: Upload Files to GitHub

You have two options:

#### Option A: Using Git Command Line (Recommended)

1. Open terminal/command prompt in the project directory
2. Initialize git and push:

```bash
# Initialize git repository
git init

# Add all files
git add .

# Commit files
git commit -m "Initial commit: StashTok app"

# Add your GitHub repository as remote
git remote add origin https://github.com/YOUR_USERNAME/stashtok.git

# Push to GitHub
git branch -M main
git push -u origin main
```

Replace `YOUR_USERNAME` with your actual GitHub username.

#### Option B: Using GitHub Web Interface

1. On your repository page, click **"uploading an existing file"**
2. Drag and drop all the project files:
   - `server.js`
   - `package.json`
   - `Dockerfile`
   - `docker-compose.yml`
   - `.dockerignore`
   - `.env.example`
   - `README.md`
   - `public/` folder with `index.html`
3. Click **"Commit changes"**

---

## Part 2: Install from GitHub

### Prerequisites on Target Server

- Docker installed ([Installation Guide](https://docs.docker.com/engine/install/))
- Docker Compose installed (usually included with Docker Desktop)
- Git installed (for cloning the repository)

### Step 1: Clone the Repository

On your server, run:

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/stashtok.git

# Navigate into the directory
cd stashtok
```

Replace `YOUR_USERNAME` with your GitHub username.

### Step 2: Configure for Your Setup

Choose your configuration scenario:

#### Scenario A: Fresh Install (StashTok + New Stash)

1. Create directories for Stash:
```bash
mkdir -p stash/{data,metadata,cache,generated,config}
```

2. Edit `docker-compose.yml` to add your media directories:
```bash
nano docker-compose.yml
```

Find the `volumes` section under `stash` service and add your media:
```yaml
volumes:
  - ./stash/data:/data
  - ./stash/metadata:/metadata
  - ./stash/cache:/cache
  - ./stash/generated:/generated
  - ./stash/config:/root/.stash
  - /path/to/your/media:/media  # Add your actual media path
```

3. Start both services:
```bash
docker-compose up -d
```

4. Configure Stash:
   - Open browser to `http://YOUR_SERVER_IP:9999`
   - Complete Stash setup wizard
   - Add your media library
   - Scan and tag your content

5. Access StashTok at `http://YOUR_SERVER_IP:3000`

#### Scenario B: Connect to Existing Stash Instance

1. Edit `docker-compose.yml`:
```bash
nano docker-compose.yml
```

2. Remove or comment out the entire `stash` service section

3. Update the `STASH_URL` in the `stashtok` service:
```yaml
services:
  stashtok:
    build: .
    container_name: stashtok
    ports:
      - "3000:3000"
    environment:
      - STASH_URL=http://YOUR_STASH_IP:9999  # Change this
      - STASH_API_KEY=                        # Add if needed
    restart: unless-stopped
```

4. If your Stash is on the same server but different Docker network:
```bash
# Find your Stash container name
docker ps | grep stash

# Create docker-compose.yml to connect to existing network
```

Or use this modified compose file:
```yaml
version: '3.8'

services:
  stashtok:
    build: .
    container_name: stashtok
    ports:
      - "3000:3000"
    environment:
      - STASH_URL=http://stash:9999
      - STASH_API_KEY=
    networks:
      - stash_default  # Connect to existing Stash network
    restart: unless-stopped

networks:
  stash_default:
    external: true  # Use existing network
```

5. Start StashTok:
```bash
docker-compose up -d
```

#### Scenario C: Using Environment Variables

1. Copy the example environment file:
```bash
cp .env.example .env
```

2. Edit `.env`:
```bash
nano .env
```

Add your configuration:
```env
STASH_URL=http://192.168.1.100:9999
STASH_API_KEY=your-api-key-if-needed
PORT=3000
```

3. Modify `docker-compose.yml` to use the env file:
```yaml
services:
  stashtok:
    build: .
    env_file:
      - .env
    ports:
      - "${PORT}:3000"
    restart: unless-stopped
```

4. Start:
```bash
docker-compose up -d
```

### Step 3: Verify Installation

1. Check if containers are running:
```bash
docker-compose ps
```

You should see:
```
NAME       IMAGE              STATUS
stashtok   stashtok:latest    Up
```

2. Check logs:
```bash
docker-compose logs -f stashtok
```

You should see:
```
TikTok-style app running on port 3000
Stash URL: http://stash:9999
```

3. Test the API:
```bash
curl http://localhost:3000/api/health
```

Should return:
```json
{"status":"ok","stashConnected":true}
```

4. Access the web interface:
   - Open browser to `http://YOUR_SERVER_IP:3000`

---

## Part 3: Updating from GitHub

When you push updates to GitHub, update your installation:

```bash
# Navigate to project directory
cd stashtok

# Pull latest changes
git pull

# Rebuild and restart containers
docker-compose down
docker-compose up -d --build
```

---

## Part 4: Advanced Configurations

### Using with Reverse Proxy (Nginx/Traefik)

#### Nginx Example

```nginx
server {
    listen 80;
    server_name stashtok.yourdomain.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

#### Docker Compose with Traefik

```yaml
version: '3.8'

services:
  stashtok:
    build: .
    container_name: stashtok
    environment:
      - STASH_URL=http://stash:9999
    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.stashtok.rule=Host(`stashtok.yourdomain.com`)"
      - "traefik.http.services.stashtok.loadbalancer.server.port=3000"
    networks:
      - traefik
      - stash-network
    restart: unless-stopped

networks:
  traefik:
    external: true
  stash-network:
    driver: bridge
```

### Custom Port Binding

Edit `docker-compose.yml`:
```yaml
ports:
  - "8080:3000"  # Access on port 8080 instead
```

### Running on Different Server from Stash

If Stash is on `192.168.1.10` and you want StashTok on `192.168.1.20`:

```yaml
services:
  stashtok:
    build: .
    environment:
      - STASH_URL=http://192.168.1.10:9999
    ports:
      - "3000:3000"
    restart: unless-stopped
```

---

## Troubleshooting

### "Connection Refused" Error

**Problem**: StashTok can't connect to Stash

**Solutions**:
1. Verify Stash is running:
```bash
curl http://localhost:9999/graphql
```

2. Check if containers can communicate:
```bash
docker exec stashtok ping stash
```

3. Verify network configuration:
```bash
docker network ls
docker network inspect stashtok_stash-network
```

### "No Clips Found"

**Problem**: API returns empty results

**Solutions**:
1. Check Stash has scanned content:
   - Open Stash UI
   - Go to Settings → Tasks
   - Run "Scan" if needed

2. Verify content has tags:
   - Check some scenes in Stash
   - Add tags if missing

3. Test API directly:
```bash
curl http://localhost:3000/api/clips
```

### Container Won't Start

**Problem**: Docker container exits immediately

**Solutions**:
1. Check logs:
```bash
docker-compose logs stashtok
```

2. Verify build completed:
```bash
docker-compose build --no-cache
```

3. Check file permissions:
```bash
ls -la
```

### Port Already in Use

**Problem**: Port 3000 is already taken

**Solution**: Change port in docker-compose.yml:
```yaml
ports:
  - "3001:3000"  # Use port 3001 instead
```

---

## Security Best Practices

### 1. Don't Expose Publicly Without Authentication

StashTok has no built-in authentication. If exposing to internet:

- Use a reverse proxy with authentication (Nginx + Basic Auth)
- Use VPN (WireGuard, Tailscale)
- Use authentication gateway (Authelia, Authentik)

### 2. Use API Key for Stash

In Stash settings:
1. Generate API key
2. Add to StashTok environment:
```yaml
environment:
  - STASH_API_KEY=your-secret-key
```

### 3. Use HTTPS

With Nginx/Traefik + Let's Encrypt for SSL certificates

### 4. Restrict Docker Networks

Only allow necessary communication between containers

---

## Useful Commands

```bash
# View all containers
docker-compose ps

# View logs
docker-compose logs -f

# Restart services
docker-compose restart

# Stop services
docker-compose down

# Stop and remove volumes
docker-compose down -v

# Rebuild containers
docker-compose build --no-cache

# Update and restart
git pull && docker-compose up -d --build

# Access container shell
docker exec -it stashtok sh

# View resource usage
docker stats stashtok
```

---

## Next Steps

- ⭐ Star the repository on GitHub
- 🐛 Report issues on GitHub Issues page
- 🔧 Contribute improvements via Pull Requests
- 📖 Read the main README.md for feature documentation

---

**Need Help?** Create an issue on GitHub with:
- Your docker-compose.yml (remove sensitive info)
- Container logs: `docker-compose logs`
- System info: OS, Docker version
