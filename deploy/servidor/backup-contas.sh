#!/usr/bin/env bash
# Backup simples da base de dados das contas (Tasca).
# Instalar no servidor (CT 107):
#   cp deploy/servidor/backup-contas.sh /usr/local/bin/backup-contas.sh
#   chmod +x /usr/local/bin/backup-contas.sh
#   (cron) 0 3 * * * /usr/local/bin/backup-contas.sh >> /var/log/tasca-backup.log 2>&1
set -euo pipefail
DEST="${1:-/opt/backups/tasca}"
CT_NAME="${CT_NAME:-servidor-contas-1}"
mkdir -p "$DEST"
TS=$(date +%F_%H%M%S)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

docker cp "$CT_NAME:/dados/contas.db" "$TMP/contas.db"
docker cp "$CT_NAME:/dados/contas.db-wal" "$TMP/contas.db-wal" 2>/dev/null || true
docker cp "$CT_NAME:/dados/contas.db-shm" "$TMP/contas.db-shm" 2>/dev/null || true

tar -czf "$DEST/contas-$TS.tgz" -C "$TMP" .
find "$DEST" -name 'contas-*.tgz' -mtime +14 -delete
echo "backup ok: $DEST/contas-$TS.tgz"
