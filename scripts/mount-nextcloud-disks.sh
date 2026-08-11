#!/usr/bin/env bash
# mount-nextcloud-disks.sh
# Execute este script diretamente no notebook, fora do Hermes:
#   ssh root@100.68.182.27
#   bash /root/nextcloud/scripts/mount-nextcloud-disks.sh
set -euo pipefail

echo "[1/3] Criando pontos de montagem..."
mkdir -p /mnt/nextcloud-data /backup/mirror /backup/restic-repo

echo "[2/3] Montando discos..."
mount /dev/sdb1 /mnt/nextcloud-data
mount /dev/ubuntu-vg/backup-lv /backup

echo "[3/3] Ajustando permissões..."
chown -R 33:33 /mnt/nextcloud-data
chmod 750 /mnt/nextcloud-data
chown -R root:root /backup

echo "Atualizando /etc/fstab..."
cat >> /etc/fstab << 'FSTAB'

# Nextcloud data SSD USB
/dev/sdb1 /mnt/nextcloud-data ext4 defaults,noatime 0 2

# Backup LV
/dev/ubuntu-vg/backup-lv /backup ext4 defaults,noatime 0 2
FSTAB

echo "Testando fstab..."
mount -a

echo "Discos montados com sucesso!"
