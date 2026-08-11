# Integração n8n + Backup + Telegram

## Objetivo
O n8n fica responsável por orquestração, monitoramento, relatórios e alertas.
O backup continua sendo executado pelos scripts locais.

## Workflow sugerido no n8n

### 1. Executar backup via SSH
- Node: **SSH**
- Comando: `bash /root/nextcloud/scripts/backup-nextcloud.sh backup`

### 2. Verificar sucesso
- Node: **IF**
- Condição: exit code = 0 OU arquivo de log `/var/log/backup-nextcloud.log` contém "Backup concluído!"

### 3. Enviar alerta no Telegram
- Node: **Telegram**
- Mensagem de sucesso:
  ```
  ✅ Backup Nextcloud concluído

  📁 Dados: espelhados para /backup/mirror
  🗄️ Banco: dump salvo em /backup
  📦 Restic: snapshot criado
  🕐 $(date)
  ```

- Mensagem de falha:
  ```
  ❌ ERRO no backup Nextcloud

  🔍 Verifique o log: /var/log/backup-nextcloud.log
  🕐 $(date)
  ```

## Agendamento
No n8n, configurar trigger:
- **Cron**: `0 2 * * *` (diariamente às 02:00)
- **Interval**: a cada 1 hora para o mirror: `0 * * * *`

## Variáveis de ambiente
- `TELEGRAM_BOT_TOKEN` — token do bot
- `TELEGRAM_CHAT_ID` — seu chat/user alvo

## Observações
- Não exponha o n8n diretamente à Internet sem autorização
- Use apenas acesso local ou VPN/Tailscale
- O n8n não copia arquivos individuais; ele apenas executa o script de backup e notifica
