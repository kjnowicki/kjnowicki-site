## Turning a Daily Annoyance Into a Real Deployed Service

I had dabbled in Python scripting for years (including PyTest + Azure SDK work professionally), but I wanted to build and operate a real, continuously running Python service end-to-end. Sharing Instagram, X/Twitter, Reddit, or Facebook links on Discord regularly resulted in broken or missing video embeds, so I built **Membedder**:

- **Multi-platform media handling**: Dedicated handlers for Instagram, X/Twitter, Reddit, and Facebook paired with `ffmpeg` inside a lean `python:3.11-slim` Docker image.
- **Interactive Discord UX**: Dynamic `ExpandCarouselButton` views for multi-slide posts, background cleanup of expired tracked embeds, and yearly channel/thread summary generation.
- **Full GitHub CI/CD lifecycle**: Applying professional delivery habits to a personal bot—automated builds and containerized deployment straight to my own server.
