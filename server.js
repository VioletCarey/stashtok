const express = require('express');
const axios = require('axios');
const path = require('path');
const cors = require('cors');

const app = express();
const PORT = process.env.PORT || 3000;

// Stash App configuration from environment variables
const STASH_URL = process.env.STASH_URL || 'http://stash:9999';
const STASH_API_KEY = process.env.STASH_API_KEY || '';

app.use(cors());
app.use(express.json());
app.use(express.static('public'));

// GraphQL query to fetch random scenes/clips from Stash
const getRandomScenesQuery = (tags = [], limit = 10) => {
  const tagFilter = tags.length > 0 ? `tags: { value: [${tags.map(t => `"${t}"`).join(',')}], modifier: INCLUDES_ALL }` : '';
  
  return {
    query: `
      query FindScenes {
        findScenes(
          scene_filter: {
            ${tagFilter}
          }
          filter: {
            per_page: ${limit}
            sort: "random"
          }
        ) {
          count
          scenes {
            id
            title
            details
            url
            paths {
              screenshot
              preview
              stream
              webp
            }
            tags {
              id
              name
            }
            performers {
              id
              name
            }
            studio {
              id
              name
            }
            file {
              duration
              video_codec
              width
              height
            }
          }
        }
      }
    `
  };
};

// GraphQL query to fetch all available tags
const getTagsQuery = () => {
  return {
    query: `
      query AllTags {
        allTags {
          id
          name
          scene_count
        }
      }
    `
  };
};

// Helper function to make GraphQL requests to Stash
async function stashGraphQL(query) {
  try {
    const headers = {
      'Content-Type': 'application/json',
    };
    
    if (STASH_API_KEY) {
      headers['ApiKey'] = STASH_API_KEY;
    }

    const response = await axios.post(`${STASH_URL}/graphql`, query, { headers });
    return response.data;
  } catch (error) {
    console.error('Stash API Error:', error.message);
    throw error;
  }
}

// API endpoint to get random clips
app.get('/api/clips', async (req, res) => {
  try {
    const tags = req.query.tags ? req.query.tags.split(',') : [];
    const limit = parseInt(req.query.limit) || 10;
    
    const query = getRandomScenesQuery(tags, limit);
    const data = await stashGraphQL(query);
    
    if (data.errors) {
      return res.status(500).json({ error: 'GraphQL errors', details: data.errors });
    }
    
    const scenes = data.data.findScenes.scenes.map(scene => ({
      id: scene.id,
      title: scene.title || 'Untitled',
      description: scene.details || '',
      videoUrl: `${STASH_URL}${scene.paths.stream}`,
      thumbnailUrl: `${STASH_URL}${scene.paths.screenshot}`,
      previewUrl: scene.paths.webp ? `${STASH_URL}${scene.paths.webp}` : null,
      duration: scene.file?.duration || 0,
      tags: scene.tags.map(t => t.name),
      performers: scene.performers.map(p => p.name),
      studio: scene.studio?.name || null,
      resolution: scene.file ? `${scene.file.width}x${scene.file.height}` : null
    }));
    
    res.json({ clips: scenes, count: data.data.findScenes.count });
  } catch (error) {
    console.error('Error fetching clips:', error);
    res.status(500).json({ error: 'Failed to fetch clips from Stash', message: error.message });
  }
});

// API endpoint to get available tags
app.get('/api/tags', async (req, res) => {
  try {
    const query = getTagsQuery();
    const data = await stashGraphQL(query);
    
    if (data.errors) {
      return res.status(500).json({ error: 'GraphQL errors', details: data.errors });
    }
    
    const tags = data.data.allTags
      .filter(tag => tag.scene_count > 0)
      .map(tag => ({
        id: tag.id,
        name: tag.name,
        count: tag.scene_count
      }))
      .sort((a, b) => b.count - a.count);
    
    res.json({ tags });
  } catch (error) {
    console.error('Error fetching tags:', error);
    res.status(500).json({ error: 'Failed to fetch tags from Stash', message: error.message });
  }
});

// Health check endpoint
app.get('/api/health', async (req, res) => {
  try {
    await axios.get(`${STASH_URL}/graphql`);
    res.json({ status: 'ok', stashConnected: true });
  } catch (error) {
    res.status(503).json({ status: 'error', stashConnected: false, message: error.message });
  }
});

// Serve the frontend
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`TikTok-style app running on port ${PORT}`);
  console.log(`Stash URL: ${STASH_URL}`);
});
