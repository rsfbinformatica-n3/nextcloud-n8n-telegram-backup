#!/usr/bin/env bash
# mirror-nextcloud.sh — espelhamento unidirecional SSD -> /backup/mirror
set -euo pipefail

SRC="/mnt/nextcloud-data"
DST="/backup/mirror/nextcloud-data"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"; }

if [ ! -d "$SRC" ]; then
  log "ERRO: diretório origem $SRC não existe"
  exit 1
fi

log "Iniciando espelhamento..."
rsync -av --delete "$SRC/" "$DST/"
log "Espelhamento concluído!"
