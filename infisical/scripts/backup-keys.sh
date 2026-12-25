#!/usr/bin/env bash
# Offline backup of ENCRYPTION_KEY and AUTH_SECRET from .env.
# Usage: ./scripts/backup-keys.sh <backup-dir>
#   e.g. ./scripts/backup-keys.sh ~/Documents/Infisical-keys-backup
#
# Writes a single file containing ONLY the two keys (not the full .env)
# outside the infisical project directory. Store this file offline
# (password manager + printed copy). Losing these keys = permanent loss
# of every secret stored in Infisical.

set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <backup-dir>" >&2
  exit 1
fi

ENV_FILE="${1:-}/../.env"
BACKUP_DIR="$1"
ENV_FILE="$(cd "$(dirname "$0")/.." && pwd)/.env"

if [ ! -f "$ENV_FILE" ]; then
  echo "ERROR: .env not found at $ENV_FILE" >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR"

ENCRYPTION_KEY=$(grep '^ENCRYPTION_KEY=' "$ENV_FILE" | cut -d= -f2-)
AUTH_SECRET=$(grep '^AUTH_SECRET=' "$ENV_FILE" | cut -d= -f2-)

if [ -z "$ENCRYPTION_KEY" ] || [ -z "$AUTH_SECRET" ]; then
  echo "ERROR: ENCRYPTION_KEY or AUTH_SECRET missing in .env" >&2
  exit 1
fi

BACKUP_FILE="$BACKUP_DIR/infisical-keys-backup.txt"
cat > "$BACKUP_FILE" <<EOF
Infisical encryption key backup — DO NOT SHARE
Generated: $(date -u +%Y-%m-%dT%H:%M:%SZ)
Project: $(cd "$(dirname "$0")/.." && pwd)

ENCRYPTION_KEY=${ENCRYPTION_KEY}
AUTH_SECRET=${AUTH_SECRET}

WARNING: This file contains the keys that encrypt every secret stored in
Infisical. Losing them means permanent loss of all stored secrets.
Store offline (password manager + printed copy). Never commit to git.
EOF

chmod 600 "$BACKUP_FILE"
echo "Wrote offline key backup to $BACKUP_FILE (not in git, outside project dir)"
