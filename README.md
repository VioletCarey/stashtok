# StashTok 🎬

A TikTok-style web application that displays content from your Stash App instance in a vertical scrolling, mobile-friendly interface.

## Features ✨

- **TikTok-Style Interface**: Vertical scrolling with snap-to-video behavior
- **Random Content**: Fetches random clips and scenes from your Stash library
- **Tag Filtering**: Filter content by tags from your Stash collection
- **Auto-Play**: Videos automatically play as you scroll
- **Touch Controls**: Tap to play/pause, swipe to navigate
- **Responsive Design**: Works on desktop and mobile devices
- **Docker Support**: Easy deployment with Docker and Docker Compose

## Prerequisites 📋

- Docker and Docker Compose installed
- A running Stash App instance (or use the included docker-compose setup)
- Content tagged in your Stash library

## Quick Start 🚀

### Option 1: Connect to Existing Stash Instance

If you already have Stash running:

1. Clone or download this repository
2. Edit `docker-compose.yml` and remove the `stash` service
3. Update the `STASH_URL` environment variable to point to your Stash instance
4. Run:

```bash
docker-compose up -d stashtok
```

### Option 2: Fresh Install with Stash

To set up both StashTok and Stash:

1. Clone or download this repository
2. Create the required directories:

```bash
mkdir -p stash/{data,metadata,cache,generated,config}
```

3. Edit `docker-compose.yml` to mount your media directories:

```yaml
volumes:
  - /path/to/your/media:/media
```

4. Run:

```bash
docker-compose up -d
```

5. Configure Stash:
   - Access Stash at http://localhost:9999
   - Complete the initial setup wizard
   - Add your media library and scan for content
   - Tag your content

6. Access StashTok at http://localhost:3000

## Configuration ⚙️

### Environment Variables

Create a `.env` file or modify the docker-compose.yml:

```env
STASH_URL=http://stash:9999        # URL of your Stash instance
STASH_API_KEY=                      # Optional: API key for authentication
PORT=3000                           # Port for StashTok app
```

### Connecting to External Stash

If your Stash instance is on a different server:

```env
STASH_URL=http://192.168.1.100:9999
```

Or with a domain:

```env
STASH_URL=https://stash.yourdomain.com
```

## Usage 📱

### Navigation
- **Scroll/Swipe**: Navigate between videos
- **Tap Video**: Play/pause
- **Volume Button**: Toggle mute/unmute

### Filtering by Tags
1. Click the "🏷️ Filter by Tags" button at the top
2. Select one or more tags
3. Click "Apply Filter"
4. Videos will reload with only selected tags

## API Endpoints 🔌

### Get Random Clips
```
GET /api/clips?tags=tag1,tag2&limit=10
```

### Get Available Tags
```
GET /api/tags
```

### Health Check
```
GET /api/health
```

## Development 🛠️

### Running Locally (without Docker)

1. Install dependencies:
```bash
npm install
```

2. Set environment variables:
```bash
export STASH_URL=http://localhost:9999
```

3. Run the server:
```bash
npm start
```

Or with auto-reload:
```bash
npm run dev
```

## Troubleshooting 🔧

### No Videos Appearing
- Check that Stash is running and accessible
- Verify the `STASH_URL` is correct
- Ensure your Stash library has scanned content
- Check browser console for errors

### Videos Not Playing
- Check browser compatibility (modern browsers required)
- Verify video codecs are supported (H.264 recommended)
- Check network connectivity to Stash

### Connection Errors
- Verify both containers are on the same network
- Check firewall settings
- Review Docker logs: `docker-compose logs stashtok`

### API Key Authentication
If your Stash requires an API key:
1. Generate an API key in Stash settings
2. Add it to the environment variable:
```env
STASH_API_KEY=your-api-key-here
```

## Architecture 🏗️

```
┌─────────────────┐
│   Browser       │
│  (Frontend)     │
└────────┬────────┘
         │
         │ HTTP
         ▼
┌─────────────────┐
│   StashTok      │
│  (Express API)  │
└────────┬────────┘
         │
         │ GraphQL
         ▼
┌─────────────────┐
│   Stash App     │
│  (Media Server) │
└─────────────────┘
```

## Tech Stack 💻

- **Frontend**: Vanilla JavaScript, HTML5, CSS3
- **Backend**: Node.js, Express
- **API**: GraphQL (Stash API)
- **Containerization**: Docker, Docker Compose

## Performance Tips ⚡

- Use H.264 video codec for best compatibility
- Enable hardware acceleration in Stash for transcoding
- Adjust video resolution in Stash for mobile devices
- Use SSD storage for Stash cache and generated files

## Security Notes 🔒

- This app is designed for local/private network use
- Do not expose to the internet without proper authentication
- Use HTTPS if accessing over untrusted networks
- Consider setting up API key authentication in Stash

## Roadmap 🗺️

- [ ] User accounts and favorites
- [ ] Playlist creation
- [ ] Advanced filters (performers, studios, date range)
- [ ] Search functionality
- [ ] Share functionality
- [ ] Dark/Light theme toggle
- [ ] PWA support for mobile installation

## Contributing 🤝

Feel free to submit issues, fork the repository, and create pull requests for any improvements.

## License 📄

MIT License - feel free to use this project however you'd like!

## Acknowledgments 🙏

- Built for the [Stash App](https://github.com/stashapp/stash) community
- Inspired by TikTok's user interface

---

**Note**: This is an unofficial third-party application and is not affiliated with or endorsed by Stash App or TikTok.
