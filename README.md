# 🎬 Media Server Stack

This repo provides a full self-hosted media server setup using Docker Compose:

- **Jellyfin** – Media server
- **Jellyseerr** – Requests manager
- **Radarr** – Movies
- **Sonarr** – TV Shows
- **Lidarr** – Music
- **Prowlarr** – Indexer manager
- **qBittorrent** – Torrent client
- **FlareSolverr** – Captcha solver

Authentication for qbittorrent:
docker logs qbittorrent 2>&1 | grep -i "temporary password"

## 🚀 Getting Started

1. Clone this repo:

   ```bash
   git clone https://github.com/Mark-Ameka/media-server-stack.git
   cd media-server-stack
   ```

2. Environment:

   ```bash
   Make a copy of .env.example and rename it to .env
   ```

3. qBittorent:

   ```bash
   To make an account:

   NEW_QBT_USERNAME=myuser NEW_QBT_PASSWORD='MyStrongPass123!' ./set-qbt-credentials.sh
   ```

4. Make Directories:

   ```bash
   mkdir -p ./volumes/data/downloads ./volumes/data/media/movies ./volumes/data/media/tv

   sudo chown -R $USER:$USER ./volumes/data
   sudo chmod -R 775 ./volumes/data
   ```
