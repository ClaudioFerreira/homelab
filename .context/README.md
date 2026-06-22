# 🏠 Contexto do Homelab

Este diretório contém o contexto estruturado do seu Homelab rodando no Ubuntu Desktop. O objetivo deste diretório `.context` é manter uma visão geral sobre os serviços instalados, portas, volumes, redes e status, além de registrar alterações para evitar ter que analisar todo o diretório repetidamente.

---

## 📂 Estrutura de Pastas do Homelab

*   **`backups/`**: Contém cópias de segurança de serviços (ex: backups do Portainer).
*   **`configs/`**: Destinado a arquivos de configuração globais (atualmente vazio).
*   **`logs/`**: Destinado a logs centralizados (atualmente vazio).
*   **`services/`**: Contém as configurações do Docker Compose e pastas de dados locais para cada um dos serviços ativos ou em testes.
*   **`stacks/`**: Diretório contendo um arquivo `template.yml` e subpastas de stacks. As subpastas estão atualmente vazias (possível controle do Portainer ou preparado para futuras stacks organizadas).
*   **`storage/`**: Armazenamento persistente para dados pesados (ex: dados do MinIO).
*   **`volumes/`**: Pasta destinada a volumes nomeados mapeados localmente (atualmente vazia).

---

## 📊 Tabela Geral de Serviços

| Serviço | Diretório Docker Compose | Imagem | Portas Expostas | Rede Docker | Volumes / Persistência | Status Atual |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Nginx Proxy Manager** | `services/nginx-proxy-manager` | `jc21/nginx-proxy-manager:latest` | `80`, `81`, `443` | `proxy` (external) | `./data`, `./letsencrypt` | **Ativo** |
| **Homarr** | `services/homarr` | `ghcr.io/ajnart/homarr:latest` | `7575` | `proxy` | `./config`, `/var/run/docker.sock` | **Ativo** |
| **Heimdall** | `services/heimdall` | `lscr.io/linuxserver/heimdall:latest` | `8085`, `8743` | `proxy` | `./config` | **Ativo** |
| **Uptime Kuma** | `services/uptime-kuma` | `louislam/uptime-kuma:latest` | `3001` | `proxy` | `./data` | **Ativo** |
| **Netdata** | `services/netdata` | `netdata/netdata:latest` | `19999` | `default` | Volumes nomeados + mapeamento host em `/host` | **Ativo** |
| **MinIO** | `services/minio` | `minio/minio:latest` | `9002`, `9003` | `proxy` | `~/homelab/storage/minio` | **Ativo** |
| **Nextcloud** | `services/nextcloud` | `nextcloud:latest`, `mariadb:latest` | `8080` | `proxy, default` | Volumes nomeados (`db`, `nextcloud`) | **Ativo** |
| **N8N Stack** | `services/n8n` | `n8n`, `evolution-api`, `postgres`, `redis` | `5678`, `8081` | `automations, proxy` | Volumes nomeados + `./init-db.sql` | **Ativo** |
| **Code Server** | `services/code-server` | `lscr.io/linuxserver/code-server:latest` | `8443` | `proxy` | `./config`, `~/homelab` (workspace) | **Ativo** |
| **Watchtower** | `services/watchtower` | `containrrr/watchtower` | Nenhuma | `internal` (external) | `/var/run/docker.sock` | **Ativo** |
| **Portainer & Agent** | Manual (`docker run`) | `portainer/portainer-ce`, `portainer/agent` | `8000`, `9000`, `9001`, `9443` | `default` | Volume `portainer_data` | **Ativo** |

---

## 🛡️ Análise de Segurança & Credenciais (Pontos de Atenção)

Todas as credenciais sensíveis (do MinIO, Nextcloud, Code Server e N8N) foram extraídas para arquivos `.env` locais que são ignorados pelo Git. Modelos `.env.example` foram adicionados em cada pasta de serviço correspondente. 

> [!IMPORTANT]
> Recomenda-se alterar as senhas padrão nos arquivos `.env` locais (que não são versionados) para senhas exclusivas e robustas antes de expor os serviços à rede externa.

---

## 🛠️ Como Atualizar este Contexto

Toda vez que uma alteração for feita neste diretório:
1.  Atualize o arquivo estruturado `services.json` refletindo novas portas, novos serviços ou caminhos.
2.  Atualize a tabela no `README.md`.
3.  Insira uma linha no arquivo `CHANGELOG.md` detalhando o que foi feito, o autor (Antigravity ou Usuário) e a data/hora.
