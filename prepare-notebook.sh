#!/bin/bash
# Preparação do Nextcloud no notebook
# Execute APÓS formatar os discos

set -e

echo "=== Montando SSD USB ==="
mount /dev/sdb1 /mnt/nextcloud-data
mkdir -p /mnt/nextcloud-data

echo "=== Montando backup-lv ==="
mount /dev/ubuntu-vg/backup-lv /backup
mkdir -p /backup/mirror /backup/restic-repo

echo "=== Ajustando permissões ==="
chown -R 33:33 /mnt/nextcloud-data
chmod 750 /mnt/nextcloud-data

echo "=== Atualizando fstab ==="
cat >> /etc/fstab << 'FSTAB'

# Nextcloud data SSD USB
/dev/sdb1 /mnt/nextcloud-data ext4 defaults,noatime 0 2

# Backup LV
/dev/ubuntu-vg/backup-lv /backup ext4 defaults,noatime 0 2
FSTAB

echo "=== Testando fstab ==="
mount -a

echo "=== Preparando diretórios de backup ==="
mkdir -p /backup/mirror/nextcloud-data
mkdir -p /backup/restic-repo
chown -R root:root /backup

echo "Pronto! Agora execute:"
echo "1. cd /root/nextcloud"
echo "2. docker compose down"
echo "3. docker compose up -d"
echo "4. ./scripts/backup-nextcloud.sh"
