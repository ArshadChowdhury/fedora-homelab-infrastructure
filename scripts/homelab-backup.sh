#!/usr/bin/env bash
set -euo pipefail

STACK_DIR="/opt/homelab"
BACKUP_DIR="/var/backups/homelab"
TIMESTAMP="$(date +%F_%H-%M-%S)"
TMP_DIR="$(mktemp -d)"
VOLUMES=("homelab_pihole_data" "homelab_kuma_data" "homelab_caddy_data" "homelab_caddy_config")

cleanup() {
    docker compose -f "$STACK_DIR/docker-compose.yml" start >/dev/null 2>&1 || true
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

mkdir -p "$BACKUP_DIR" "$TMP_DIR/volumes"

# Pause containers briefly for consistent SQLite database snapshots
docker compose -f "$STACK_DIR/docker-compose.yml" stop

# Copy Compose, Caddy, and environment files
cp -a "$STACK_DIR/docker-compose.yml" "$STACK_DIR/Caddyfile" "$TMP_DIR/"
[ -f "$STACK_DIR/.env" ] && cp -a "$STACK_DIR/.env" "$TMP_DIR/"

# Archive each named Docker volume (:Z relabels temp mount for SELinux)
for VOL in "${VOLUMES[@]}"; do
    if docker volume inspect "$VOL" >/dev/null 2>&1; then
        docker run --rm \
            -v "${VOL}:/source:ro" \
            -v "$TMP_DIR/volumes:/backup:Z" \
            alpine:latest \
            tar -czf "/backup/${VOL}.tar.gz" -C /source .
    fi
done

# Resume containers immediately
docker compose -f "$STACK_DIR/docker-compose.yml" start

# Bundle into a restricted-permission archive and prune backups older than 14 days
tar -czf "$BACKUP_DIR/homelab-backup-${TIMESTAMP}.tar.gz" -C "$TMP_DIR" .
chmod 600 "$BACKUP_DIR/homelab-backup-${TIMESTAMP}.tar.gz"
find "$BACKUP_DIR" -maxdepth 1 -type f -name "homelab-backup-*.tar.gz" -mtime +14 -delete
