# Deploy Nextcloud no notebook (192.168.0.200)

## Pré-requisitos no notebook
- Docker instalado
- Docker Compose V2 instalado
- Acesso SSH funcional para `root` ou usuário com permissão docker

## Passo 1 — Copiar arquivos para o notebook
```bash
scp /root/.hermes/setups/nextcloud/.env root@192.168.0.200:/root/nextcloud/.env
scp /root/.hermes/setups/nextcloud/docker-compose.port-direct.yml root@192.168.0.200:/root/nextcloud/docker-compose.yml
```

## Passo 2 — Criar diretório e subir stack
```bash
ssh root@192.168.0.200
mkdir -p /root/nextcloud
cd /root/nextcloud
docker compose up -d
```

## Passo 3 — Aguardar inicialização
```bash
docker compose ps
# Esperar até db, redis e app aparecerem como "healthy" / "running"
```

## Passo 4 — Acessar
- URL: http://192.168.0.200:8080
- Login: admin
- Senha: ver arquivo `.env` no notebook

## Passo 5 — Pós-instalação
- Acessar como admin e criar usuários
- Configurar sincronização desktop/mobile
- Ajustar TRUSTED_DOMAINS conforme necessidade

## Notas
- Os dados ficam em volumes Docker persistidos
- Para backup: parar stack, copiar diretórios de volumes, reiniciar
- Para atualizar: `docker compose pull && docker compose up -d`
- Se quiser HTTPS com domínio próprio, configure proxy reverso (Traefik/Nginx) e use `docker-compose.yml` com labels Traefik
