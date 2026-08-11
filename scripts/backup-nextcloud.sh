#!/usr/bin/env bash
# backup-nextcloud.sh — backup do Nextcloud com mirror + restic
set -euo pipefail

BACKUP_DIR="/backup"
MIRROR_DIR="/backup/mirror/nextcloud-data"
RESTIC_REPO="/backup/restic-repo"
NEXTCLOUD_DATA="/mnt/nextcloud-data"
NEXTCLOUD_CONFIG="/root/nextcloud"
DOCKER_VOLUMES="/var/lib/docker/volumes"
RESTIC_PASSWORD_FILE="/root/.restic-password"
DB_SECRET="/root/nextcloud/secrets/my.cnf"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"; }

backup_mysql() {
  log "Fazendo dump do MariaDB..."
  if [ ! -f "$DB_SECRET" ]; then
    echo "ERRO: segredo do banco não encontrado em $DB_SECRET"
    exit 1
  fi
  docker exec nextcloud-db-1 sh -lc "mariadb-dump --defaults-extra-file=/host-secrets/my.cnf nextcloud" > "$BACKUP_DIR/nextcloud-db-$(date +%Y%m%d-%H%M%S).sql"
}

backup_mirror() {
  log "Sincronizando dados para mirror..."
  rsync -av --delete "$NEXTCLOUD_DATA/" "$MIRROR_DIR/"
}

backup_restic() {
  log "Iniciando backup versionado com Restic..."
  export RESTIC_REPOSITORY="$RESTIC_REPO"
  export RESTIC_PASSWORD_FILE="$RESTIC_PASSWORD_FILE"

  restic backup "$NEXTCLOUD_DATA" \
    --tag nextcloud-data \
    --exclude="*.tmp" \
    --exclude="*.log" \
    --exclude="cache/*"

  restic backup "$NEXTCLOUD_CONFIG" \
    --tag nextcloud-config

  restic backup "$DOCKER_VOLUMES" \
    --tag docker-volumes

  restic forget \
    --keep-daily 7 \
    --keep-weekly 4 \
    --keep-monthly 6 \
    --prune

  log "Backup concluído!"
}

case "${1:-backup}" in
  backup)
    backup_mysql
    backup_mirror
    backup_restic
    ;;
  restore)
    SNAPSHOT=${2:-latest}
    log "Restaurando snapshot $SNAPSHOT..."
    export RESTIC_REPOSITORY="$RESTIC_REPO"
    export RESTIC_PASSWORD_FILE="$RESTIC_PASSWORD_FILE"
    restic restore "$SNAPSHOT" --target /tmp/restore
    log "Restauração concluída em /tmp/restore"
    ;;
  list)
    export RESTIC_REPOSITORY="$RESTIC_REPO"
    export RESTIC_PASSWORD_FILE="$RESTIC_PASSWORD_FILE"
    restic snapshots
    ;;
  *)
    echo "Uso: $0 [backup|restore <snapshot>|list]"
    exit 1
    ;;
esac
