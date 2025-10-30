#!/bin/bash

# StashTok Quick Installation Script
# This script helps you set up StashTok quickly

set -e

echo "================================"
echo "StashTok Installation Script"
echo "================================"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first:"
    echo "   https://docs.docker.com/engine/install/"
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first:"
    echo "   https://docs.docker.com/compose/install/"
    exit 1
fi

echo "✅ Docker and Docker Compose are installed"
echo ""

# Ask user about their setup
echo "How would you like to set up StashTok?"
echo ""
echo "1) Fresh install (Install both StashTok and Stash)"
echo "2) Connect to existing Stash instance on this machine"
echo "3) Connect to existing Stash instance on another machine"
echo ""
read -p "Enter your choice (1-3): " choice

case $choice in
    1)
        echo ""
        echo "Setting up fresh installation..."
        
        # Create directories
        echo "Creating Stash directories..."
        mkdir -p stash/{data,metadata,cache,generated,config}
        
        # Copy the docker-compose file
        cp docker-compose.yml docker-compose.backup.yml
        
        # Ask for media directory
        echo ""
        read -p "Enter the path to your media directory (or press Enter to skip): " media_path
        
        if [ ! -z "$media_path" ]; then
            # Add media volume to docker-compose
            sed -i "s|# - /path/to/your/media:/media|- $media_path:/media|g" docker-compose.yml
        fi
        
        echo ""
        echo "Starting services..."
        docker-compose up -d
        
        echo ""
        echo "✅ Installation complete!"
        echo ""
        echo "📍 Stash is available at: http://localhost:9999"
        echo "📍 StashTok is available at: http://localhost:3000"
        echo ""
        echo "Next steps:"
        echo "1. Open Stash at http://localhost:9999"
        echo "2. Complete the Stash setup wizard"
        echo "3. Scan your media library"
        echo "4. Add tags to your content"
        echo "5. Open StashTok at http://localhost:3000"
        ;;
        
    2)
        echo ""
        echo "Connecting to existing Stash on this machine..."
        
        # Check if Stash is running
        if docker ps | grep -q stash; then
            STASH_CONTAINER=$(docker ps --filter "name=stash" --format "{{.Names}}" | head -n 1)
            echo "Found Stash container: $STASH_CONTAINER"
            
            # Get Stash network
            STASH_NETWORK=$(docker inspect $STASH_CONTAINER --format='{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' | head -n 1)
            echo "Stash network: $STASH_NETWORK"
            
            # Modify docker-compose to remove stash service and connect to network
            cat > docker-compose.yml <<EOF
version: '3.8'

services:
  stashtok:
    build: .
    container_name: stashtok
    ports:
      - "3000:3000"
    environment:
      - STASH_URL=http://${STASH_CONTAINER}:9999
      - STASH_API_KEY=
      - PORT=3000
    networks:
      - ${STASH_NETWORK}
    restart: unless-stopped

networks:
  ${STASH_NETWORK}:
    external: true
EOF
        else
            echo "⚠️  No running Stash container found."
            echo "Please enter Stash connection details manually:"
            read -p "Stash URL (e.g., http://localhost:9999): " stash_url
            
            cat > docker-compose.yml <<EOF
version: '3.8'

services:
  stashtok:
    build: .
    container_name: stashtok
    ports:
      - "3000:3000"
    environment:
      - STASH_URL=${stash_url}
      - STASH_API_KEY=
      - PORT=3000
    restart: unless-stopped
EOF
        fi
        
        echo ""
        echo "Starting StashTok..."
        docker-compose up -d
        
        echo ""
        echo "✅ Installation complete!"
        echo "📍 StashTok is available at: http://localhost:3000"
        ;;
        
    3)
        echo ""
        read -p "Enter Stash URL (e.g., http://192.168.1.100:9999): " stash_url
        read -p "Enter Stash API Key (press Enter if not required): " api_key
        
        cat > docker-compose.yml <<EOF
version: '3.8'

services:
  stashtok:
    build: .
    container_name: stashtok
    ports:
      - "3000:3000"
    environment:
      - STASH_URL=${stash_url}
      - STASH_API_KEY=${api_key}
      - PORT=3000
    restart: unless-stopped
EOF
        
        echo ""
        echo "Starting StashTok..."
        docker-compose up -d
        
        echo ""
        echo "✅ Installation complete!"
        echo "📍 StashTok is available at: http://localhost:3000"
        ;;
        
    *)
        echo "Invalid choice. Exiting."
        exit 1
        ;;
esac

echo ""
echo "Useful commands:"
echo "  View logs:           docker-compose logs -f"
echo "  Stop services:       docker-compose down"
echo "  Restart services:    docker-compose restart"
echo "  Update application:  git pull && docker-compose up -d --build"
echo ""
