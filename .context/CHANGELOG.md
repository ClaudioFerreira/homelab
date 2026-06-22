# 📝 Registro de Alterações (Changelog)

Este arquivo registra todas as modificações, atualizações de infraestrutura e correções de segurança realizadas no diretório do Homelab.

## [1.0.0] - 2026-06-10

### Adicionado
- Criação da pasta de contexto `.context` para quardar informações e estado atual do Homelab de forma persistente.
- Arquivo `services.json` contendo a especificação em formato estruturado dos containers e caminhos.
- Arquivo `README.md` detalhando a infraestrutura do Homelab, mapeamentos de portas e redes do Docker, e análise de melhorias de segurança.
## [1.1.0] - 2026-06-10

### Modificado
- Corrigido loop de restart do Watchtower: adicionada a variável de ambiente `DOCKER_API_VERSION=1.40` no arquivo `services/watchtower/docker-compose.yml` para compatibilidade com o Docker Daemon do host.
- Atualizado o status do Watchtower para "Ativo" no `services.json` e no `README.md` de contexto.
- Organizado o dashboard Homarr: movido o `docker-compose.yml` e a pasta de configuração `config` para a subpasta dedicada `services/homarr/`. Atualizados os scripts `setup.sh`, `backup.sh` e a documentação de contexto.
- Parametrizadas as credenciais sensíveis: as senhas e chaves do MinIO, Nextcloud, Code Server, N8N e Evolution API foram extraídas para arquivos `.env` locais (não rastreados pelo Git) e criados modelos `.env.example` para versionamento, com atualizações correspondentes no contexto.
- Unificada a rede do Proxy Reverso: conectados os contêineres web-facing (Homarr, Heimdall, Uptime Kuma, MinIO, Nextcloud e N8N) à rede externa `proxy` do Nginx Proxy Manager. Bancos de dados (Postgres, MariaDB) e cache (Redis) foram mantidos isolados em suas redes privadas internas. Atualizados os arquivos de contexto `services.json` e `README.md`.
