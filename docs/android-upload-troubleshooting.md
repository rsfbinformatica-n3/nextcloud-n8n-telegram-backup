# Troubleshooting — upload de fotos no app Nextcloud Android

Checklist para diagnosticar quando o app Nextcloud no Android fica em **“aguardando para enviar”** ou mostra **“falha no upload”** ao enviar fotos para o servidor.

> Documento sanitizado: não inclui IPs privados reais, senhas, tokens, chat IDs ou chaves.

## Sintomas observados

- O app Android mostra o arquivo em `Uploads` como:
  - `Aguardando para enviar`; ou
  - `Falha no upload`.
- O computador consegue acessar/enviar arquivos normalmente.
- Tailscale/VPN aparece conectado.
- O servidor Nextcloud continua ativo e navegável.

## Diagnóstico rápido

### 1. Confirmar saúde do servidor

No host Nextcloud:

```bash
docker ps
cd /root/nextcloud && docker compose ps
df -hT / /mnt/nextcloud-data /backup
df -ih / /mnt/nextcloud-data /backup
docker exec --user www-data nextcloud-app-1 php occ status
```

Pontos esperados:

```text
maintenance: false
Nextcloud instalado: true
Espaço livre suficiente em /mnt/nextcloud-data
Container app ativo
Container db ativo
Container redis ativo
Container cron ativo
```

### 2. Conferir limites de upload

```bash
docker exec nextcloud-app-1 php -i \
  | grep -E '^(upload_max_filesize|post_max_size|max_execution_time|max_input_time|memory_limit) =>'
```

Valores recomendados para fotos/vídeos grandes:

```text
upload_max_filesize >= 1G
post_max_size >= 1G
memory_limit >= 512M
```

### 3. Verificar se o celular está chegando no servidor

Durante um teste de upload no celular, acompanhe os logs:

```bash
docker logs -f --since 2m nextcloud-app-1 2>&1 \
  | grep --line-buffered -Ei 'Nextcloud-android|"PUT /remote.php/dav|"MOVE /remote.php/dav|"MKCOL /remote.php/dav| 4[0-9][0-9] | 5[0-9][0-9] |timeout|locked|denied|error'
```

Interpretação:

| Evidência no log | Significado provável |
|---|---|
| Não aparece nada do Android | O app/celular não iniciou o envio; problema local no celular, rede, sessão ou configuração do app |
| `PUT ... 201` | Arquivo criado com sucesso no servidor |
| `HEAD ... 404` antes do `PUT` | Normal: app conferindo se o arquivo ainda não existe |
| `413` | Arquivo maior que limite do servidor/proxy |
| `401`/`403` | Sessão, autenticação ou permissão |
| `423 locked` | Lock/arquivo preso; verificar Redis/filelocking |
| `500` | Erro interno; consultar `nextcloud.log` |

### 4. Conferir o arquivo no disco

Substitua o nome pelo arquivo testado:

```bash
find /mnt/nextcloud-data -type f -iname 'NOME_DO_ARQUIVO*' \
  -printf '%TY-%Tm-%Td %TH:%TM %s %p\n'
```

Se o log mostrou `PUT ... 201` e o arquivo aparece no disco, o upload foi concluído mesmo que o Android ainda mostre uma notificação antiga.

## Checklist no celular Android

Quando o servidor está OK e o app fica em `Aguardando para enviar`:

1. Abrir `Uploads` no app Nextcloud.
2. Tocar em **retomar/play**, se a fila estiver pausada.
3. Cancelar uploads travados antigos.
4. Verificar permissões do app:

```text
Configurações Android > Apps > Nextcloud > Permissões
- Fotos e vídeos: permitir
- Arquivos e mídia: permitir
- Notificações: permitir
```

5. Remover restrição de bateria:

```text
Configurações Android > Apps > Nextcloud > Bateria
- Sem restrição / Não otimizar
```

6. Permitir dados em segundo plano:

```text
Configurações Android > Apps > Nextcloud > Dados móveis
- Dados em segundo plano: ativado
- Uso de dados sem restrição: ativado, se existir
```

7. Revisar envio automático dentro do Nextcloud:

```text
Nextcloud > Configurações > Envio automático
- Desativar temporariamente “somente Wi-Fi” para teste
- Desativar temporariamente “somente carregando” para teste
- Confirmar a pasta de destino
```

8. Confirmar que a VPN/Tailscale está conectada quando estiver fora da rede local.

## Quando limpar cache não resolve

Se permissões, bateria, dados, fila e cache já foram revisados e o app ainda não inicia `PUT` no servidor, recrie a sessão do app:

1. Remover a conta no app Nextcloud.
2. Fechar o app completamente.
3. Adicionar a conta novamente usando a URL correta do servidor.
4. Testar primeiro um upload manual pequeno.
5. Só depois reativar o envio automático.

Se ainda não resolver:

1. Desinstalar o app Nextcloud.
2. Reiniciar o celular.
3. Instalar novamente pela Play Store/F-Droid.
4. Logar novamente.
5. Testar upload manual pequeno.

## Reconfiguração do app

Use a URL do servidor conforme o ambiente:

```text
Via Tailscale/VPN: http://<TAILSCALE_IP_DO_SERVIDOR>:8080
Via rede local:    http://<IP_LOCAL_DO_SERVIDOR>:8080
```

Não use:

```text
localhost
```

No celular, `localhost` aponta para o próprio celular, não para o servidor Nextcloud.

## Destino típico das fotos

Exemplo de destino usado no app:

```text
/Photos/Arquivo S24Fe
```

## Caso validado

Em um caso real, o app Android ficou parado em `Aguardando para enviar`. O servidor não recebia nenhuma requisição `PUT`, enquanto o computador acessava normalmente. Após remover/reinstalar o app e configurar a conta novamente:

```text
HEAD /remote.php/dav/files/.../arquivo.png -> 404
PUT  /remote.php/dav/files/.../arquivo.png -> 201
PROPFIND do arquivo -> 207
preview do arquivo -> 200
```

Conclusão do caso: servidor saudável; a causa provável era fila/sessão local corrompida no app Android. A reinstalação e reconfiguração resolveram.

## Correções secundárias úteis

Se o log indicar arquivo padrão ausente, como `Templates/Readme.md`, recrie e faça scan:

```bash
mkdir -p /mnt/nextcloud-data/<USUARIO>/files/Templates
printf '# Templates\n' > /mnt/nextcloud-data/<USUARIO>/files/Templates/Readme.md
chown -R 33:33 /mnt/nextcloud-data/<USUARIO>/files/Templates
docker exec --user www-data nextcloud-app-1 php occ files:scan <USUARIO>
```

Use `<USUARIO>` como placeholder. Não documente senhas, tokens, IPs privados reais ou dados pessoais em repositórios públicos.
