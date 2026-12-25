# docker-compose-collection
 server docker compose files

## Stacks

| Folder | App |
|---|---|
| `Browser/` | Browser stack |
| `Glance/` | Glance dashboard |
| `Netdata/` | Netdata monitoring |
| `ai-stack/` | Ollama + Open WebUI + Qdrant |
| `collabora/` | Collabora Online |
| `dashy/` | Dashy dashboard |
| `heimdall/` | Heimdall dashboard |
| `homeassistant/` | Home Assistant |
| `immich/` | Immich photo library |
| `infisical/` | Infisical secrets management |
| `jellyfin/` | Jellyfin media server |
| `n8n/` | n8n automation + ngrok |
| `nextcloud/` | Nextcloud |
| `nginx_reverse_proxy/` | nginx reverse proxy |
| `overseerr/` | Overseerr |
| `pi-health/` | Pi health monitoring |
| `plex/` | Plex |
| `portainer/` | Portainer |
| `prowlarr/` | Prowlarr |
| `witty/` | Witty |

## New-stack convention

New stacks should follow the `infisical/` template:

- `docker-compose.yml` — Compose v2 (no obsolete `version:` key), explicit
  `container_name`, `restart: unless-stopped`, `deploy.resources.limits`
  for resource caps
- **No secrets in the repo** — reference `${VAR}` and ship a `.env.example` with
  placeholders only; `.env` is gitignored
- A `README.md` in the stack folder covering security posture and deploy steps
  (including Portainer → Stacks → Add stack → Repository)
