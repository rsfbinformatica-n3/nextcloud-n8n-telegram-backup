# Nextcloud + n8n + Telegram Backup

Projeto de Nextcloud containerizado com backup automatizado e alertas via Telegram/n8n.

## Estrutura

```
.
├── docker-compose.yml                # Stack principal do Nextcloud
├── docker-compose.port-direct.yml    # Stack com portas diretas (0.0.0.0)
├── docker-compose.n8n.yml            # Stack do n8n
├── scripts/
│   ├── backup-nextcloud.sh           # Backup completo + Restic
│   ├── mirror-nextcloud.sh           # Espelhamento rsync horário
│   ├── mount-nextcloud-disks.sh      # Montagem de discos
│   ├── setup-nextcloud-disks.sh      # Formatação de discos
│   └── write-mycnf.py                # Gera .my.cnf para MariaDB
├── n8n-workflow-backup-telegram.json  # Workflow do n8n
├── n8n-backup-telegram.md             # Documentação da integração
└── docs/
    └── android-upload-troubleshooting.md # Checklist de upload no app Android
```

## Requisitos

- Ubuntu 22.04+
- Docker Engine + Compose v2
- 4 GB RAM mínimo
- SSD USB para dados do Nextcloud
- Volume LVM ou disco para backups

## Deploy rápido

1. **Prepare os discos**
   ```bash
   chmod +x scripts/setup-nextcloud-disks.sh
   sudo ./scripts/setup-nextcloud-disks.sh
   ```

2. **Ajuste as senhas**
   - Edite `docker-compose.port-direct.yml`
   - Substitua todos os `SUBSTITUA_PELA_SENHA_REAL` por senhas seguras

3. **Suba o Nextcloud**
   ```bash
   docker compose -f docker-compose.port-direct.yml up -d
   ```

4. **Monte os discos**
   ```bash
   chmod +x scripts/mount-nextcloud-disks.sh
   sudo ./scripts/mount-nextcloud-disks.sh
   ```

5. **Configure o n8n**
   ```bash
   docker compose -f docker-compose.n8n.yml up -d
   ```

6. **Importe o workflow no n8n**
   - Acesse `http://localhost:5678`
   - Importe `n8n-workflow-backup-telegram.json`
   - Configure credenciais SSH e Telegram
   - Ajuste o `chatId` no workflow

## Backup

### Automático (cron)
```bash
crontab -l
# 0 2 * * * /root/nextcloud/scripts/backup-nextcloud.sh
# 0 * * * * /root/nextcloud/scripts/mirror-nextcloud.sh
```

### Manual
```bash
./scripts/backup-nextcloud.sh backup
```

## Variáveis importantes

| Variável | Descrição |
|----------|-----------|
| `MARIADB_ROOT_PASSWORD` | Senha root do MariaDB |
| `MARIADB_PASSWORD` | Senha do usuário nextcloud |
| `REDIS_PASSWORD` | Senha do Redis |
| `NEXTCLOUD_ADMIN_PASSWORD` | Senha do admin do Nextcloud |
| `TELEGRAM_BOT_TOKEN` | Token do bot Telegram |
| `TELEGRAM_CHAT_ID` | Chat ID para alertas |

## Acesso

- Nextcloud: `http://<IP>:8080`
- n8n: `http://<IP>:5678`
- Admin: `admin` / `<sua senha>`

## Troubleshooting

- [Upload de fotos no app Nextcloud Android](docs/android-upload-troubleshooting.md): diagnóstico para fila em `aguardando para enviar`, falha de upload, logs `PUT/MOVE`, Tailscale/VPN, permissões Android e recriação da sessão do app.

## Segurança

- Não exponha diretamente à Internet sem HTTPS
- Use Tailscale para acesso remoto seguro
- Revogue chaves/credenciais antes de publicar repositórios
- Nunca commite `.env` ou arquivos com segredos
