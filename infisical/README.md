# Infisical — self-hosted secrets management

Hardened Compose stack for Infisical: the app, PostgreSQL and Redis.

## Layout

```
infisical/
├── docker-compose.yml      # app + postgres + redis (localhost-bound)
├── .env.example            # required variables, placeholders only
├── .gitignore              # ignores .env
├── README.md
└── scripts/
    └── backup-keys.sh      # offline backup of ENCRYPTION_KEY / AUTH_SECRET
```

## Security posture

- Pinned images: `infisical/infisical:v0.167.26`, `postgres:16-alpine`, `redis:7-alpine`
- Custom bridge network `infisical-internal`; postgres and redis publish **no ports** — unreachable from LAN/internet
- The app publishes **`127.0.0.1:${INFISICAL_HOST_PORT:-18080}:8080`** only (localhost, not the LAN IP)
- Redis protected with `requirepass` from the environment
- **No secrets in this repo.** `ENCRYPTION_KEY`, `AUTH_SECRET`, `POSTGRES_PASSWORD`, `REDIS_PASSWORD` (and the derived URIs) are injected from the environment
- Resource caps via `deploy.resources.limits` (cpus 2.0, memory 1.5g)
- `ENCRYPTION_KEY` / `AUTH_SECRET` must be backed up offline — losing them means permanent loss of every secret stored in Infisical

## Deploy via Portainer

1. Portainer → **Stacks** → **Add stack**
2. Choose **Repository**, point at this repo and set the compose path to `infisical/docker-compose.yml` (or upload/paste the compose file)
3. Add the environment variables from `.env.example`, with real values:
   - `INFISICAL_HOST_PORT=18080`
   - `ENCRYPTION_KEY`, `AUTH_SECRET` — **existing values, unchanged** if migrating from a running instance
   - `POSTGRES_PASSWORD`, `REDIS_PASSWORD`
   - `DB_CONNECTION_URI=postgres://infisical:${POSTGRES_PASSWORD}@infisical-postgres:5432/infisical?sslmode=disable`
   - `REDIS_URL=redis://:${REDIS_PASSWORD}@infisical-redis:6379/0`
   - `SITE_URL=http://127.0.0.1:18080`
4. Deploy

> **Migrating from an existing Compose deployment:** stop the old project first
> (`docker compose down` in the project directory), then deploy this stack in
> Portainer with the **same** `ENCRYPTION_KEY` / `AUTH_SECRET` and the **same**
> volume names (`infisical_postgres_data_v2`, `infisical_redis_data_v2`). The
> existing data is reused; do **not** regenerate the keys.

### Plain Docker Compose

```bash
cp .env.example .env    # fill in real values (or export them in the shell)
docker compose up -d
```

## Verify

```bash
docker compose config                  # validates compose, shows 127.0.0.1 binding
curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1:18080/api/status   # -> 200
docker compose port postgres 5432      # empty (no published port)
docker compose port redis 6379         # empty (no published port)
```

## Offline key backup

```bash
./scripts/backup-keys.sh ~/Documents/Infisical-keys-backup
```

Writes `infisical-keys-backup.txt` (mode 600) containing only `ENCRYPTION_KEY`
and `AUTH_SECRET`. Store it offline (password manager + printed copy). The
file lives outside the project directory and is never in git.

## Restore

1. Recreate this folder and `docker-compose.yml`.
2. Restore `ENCRYPTION_KEY` and `AUTH_SECRET` from the offline backup into the environment.
3. Restore the Postgres data (volume `infisical_postgres_data_v2` or a `pg_dump`).
4. Deploy with the original values.
