# AI stack — Ollama + Open WebUI + Qdrant

Local embedding + vector store for Hermes Agent memory (holographic "search by
meaning"). All services publish **localhost-only** ports. No secrets in this
repo — the stack is keyless.

## Layout

```
ai-stack/
├── docker-compose.yml      # ollama + open-webui + qdrant (localhost-bound)
├── README.md
└── ollama/                 # model data volume mount (not committed)
```

## Security posture

- Images: `ollama/ollama`, `ghcr.io/open-webui/open-webui:main`, `qdrant/qdrant`
- All ports bound to **`127.0.0.1`** — the Ollama API has no auth, so it must
  never be reachable from the LAN
  - Ollama `127.0.0.1:11434`
  - Open WebUI `127.0.0.1:3002`
  - Qdrant `127.0.0.1:6333`
- Resource caps via `deploy.resources.limits`:
  - ollama: cpus 1.5, memory 1g
  - open-webui: cpus 1.0, memory 512m
  - qdrant: cpus 1.0, memory 512m
- Ollama tuned: `OLLAMA_MAX_LOADED_MODELS=1`, `OLLAMA_KEEP_ALIVE=2m` (unloads after idle)
- **No secrets** — there are no API keys; everything runs locally

## Deploy via Portainer

1. Portainer → **Stacks** → **Add stack**
2. **Repository**: point at this repo, compose path `ai-stack/docker-compose.yml`
   (or upload/paste the compose file)
3. No environment variables needed
4. Deploy

### Migrating from an existing Compose deployment

Stop the old project first (`docker compose down` in the project directory),
then deploy this stack in Portainer. The bind-mount directories
(`./ollama`, `./open-webui`, `./qdrant`) are relative to the stack directory —
the existing model data is reused.

## Embedding model

```bash
docker exec ollama ollama pull all-minilm        # 46 MB, fast
# or, if recall quality needs it:
docker exec ollama ollama pull nomic-embed-text  # 274 MB
```

Then point Hermes at it (`config.yaml`, `plugins.hermes-memory-store`):

```yaml
plugins:
  hermes-memory-store:
    embeddings: on
    embedding_url: http://127.0.0.1:11434/v1
    embedding_model: all-minilm
    embedding_key_env: ""      # local — no key
```

Changing `embedding_model` rebuilds the stored vectors.

## Verify

```bash
docker compose config                       # validates compose, shows 127.0.0.1 bindings
curl -s http://127.0.0.1:11434/api/tags     # ollama responds
curl -s http://127.0.0.1:6333/collections   # qdrant responds
```

## Notes

- Qdrant is for Phase F (vault semantic search); leave it stopped if unused.
- Open WebUI is optional and never needed for the embedding path.
