#!/usr/bin/env bash
set -euo pipefail

: "${DATABASE_URL:?DATABASE_URL precisa estar definida no EnvironmentFile}"
BACKUP_DIR=/var/backups/ufla-shop
STAMP="$(date +%F-%H%M)"
DEST="$BACKUP_DIR/loja-${STAMP}.sql.gz"
TMP="$DEST.tmp"

mkdir -p "$BACKUP_DIR"
trap 'rm -f "$TMP"' EXIT
pg_dump --no-owner --no-privileges --dbname="$DATABASE_URL" | gzip -c > "$TMP"
mv -f "$TMP" "$DEST"
trap - EXIT

mapfile -t OLD_FILES < <(find "$BACKUP_DIR" -maxdepth 1 -type f -name 'loja-????-??-??-????.sql.gz' -printf '%f\n' | sort -r)
if (( ${#OLD_FILES[@]} > 7 )); then
  for old in "${OLD_FILES[@]:7}"; do
    rm -f -- "$BACKUP_DIR/$old"
  done
fi
SIZE="$(stat -c '%s' "$DEST")"
logger -t backup "backup gerado: $DEST ($SIZE bytes)"
echo "Backup gerado: $DEST ($SIZE bytes)"
