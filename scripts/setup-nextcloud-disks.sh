#!/usr/bin/env bash
# setup-nextcloud-disks.sh
# Execute este script diretamente no notebook, fora do Hermes:
#   ssh root@100.68.182.27
#   bash /root/nextcloud/scripts/setup-nextcloud-disks.sh
set -euo pipefail

echo "[1/4] Confirmando discos..."
lsblk -f /dev/sdb
read -p "Confirmar que /dev/sdb é o SSD USB SK hynix de ~119GB? (s/N): " confirm
if [[ "$confirm" != [sSyY] ]]; then
  echo "Abortado."
  exit 1
fi

echo "[2/4] Apagando tabela de partições antiga..."
wipefs -a /dev/sdb

echo "[3/4] Criando nova partição EXT4..."
echo ',,L,' | sfdisk /dev/sdb
sleep 2

echo "[4/4] Formatando partições..."
mkfs.ext4 -F -L nextcloud-data /dev/sdb1
mkfs.ext4 -F -L backup /dev/ubuntu-vg/backup-lv

echo "Pronto. Agora execute:"
echo "  bash /root/nextcloud/scripts/mount-nextcloud-disks.sh"
