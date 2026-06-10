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
| **Homarr** | `services` | `ghcr.io/ajnart/homarr:latest` | `7575` | `default` | `./config`, `/var/run/docker.sock` | **Ativo** |
| **Heimdall** | `services/heimdall` | `lscr.io/linuxserver/heimdall:latest` | `8085`, `8743` | `default` | `./config` | **Ativo** |
| **Uptime Kuma** | `services/uptime-kuma` | `louislam/uptime-kuma:latest` | `3001` | `default` | `./data` | **Ativo** |
| **Netdata** | `services/netdata` | `netdata/netdata:latest` | `19999` | `default` | Volumes nomeados + mapeamento host em `/host` | **Ativo** |
| **MinIO** | `services/minio` | `minio/minio:latest` | `9002`, `9003` | `default` | `~/homelab/storage/minio` | **Ativo** |
| **Nextcloud** | `services/nextcloud` | `nextcloud:latest`, `mariadb:latest` | `8080` | `default` | Volumes nomeados (`db`, `nextcloud`) | **Ativo** |
| **N8N Stack** | `services/n8n` | `n8n`, `evolution-api`, `postgres`, `redis` | `5678`, `8081` | `automations` | Volumes nomeados + `./init-db.sql` | **Ativo** |
| **Code Server** | `services/code-server` | `lscr.io/linuxserver/code-server:latest` | `8443` | `default` | `./config`, `~/homelab` (workspace) | **Ativo** |
| **Watchtower** | `services/watchtower` | `containrrr/watchtower` | Nenhuma | `internal` (external) | `/var/run/docker.sock` | **Erro (Loop de Restart)** |
| **Portainer & Agent** | Manual (`docker run`) | `portainer/portainer-ce`, `portainer/agent` | `8000`, `9000`, `9001`, `9443` | `default` | Volume `portainer_data` | **Ativo** |

---

## 🛡️ Análise de Segurança & Credenciais (Pontos de Atenção)

Vários arquivos de Docker Compose contêm senhas padrão ou fracas que podem ser melhoradas caso o homelab esteja exposto à rede local/internet:
1.  **MinIO**: `MINIO_ROOT_USER=admin` e `MINIO_ROOT_PASSWORD=admin12345` (Simples e insegura).
2.  **Nextcloud**: `MYSQL_ROOT_PASSWORD=senha-forte` e `MYSQL_PASSWORD=senha-forte` (Português para "strong password", possivelmente temporária/insegura).
3.  **Code Server**: `PASSWORD=minhasenha123` (Senha padrão visível e fraca).
4.  **N8N**: `N8N_BASIC_AUTH_PASSWORD=strongpass`, `AUTHENTICATION_API_KEY=supersecretkey` e banco PostgreSQL usa credenciais `evolution/evolution`.

---

## 🛠️ Como Atualizar este Contexto

Toda vez que uma alteração for feita neste diretório:
1.  Atualize o arquivo estruturado `services.json` refletindo novas portas, novos serviços ou caminhos.
2.  Atualize a tabela no `README.md`.
3.  Insira uma linha no arquivo `CHANGELOG.md` detalhando o que foi feito, o autor (Antigravity ou Usuário) e a data/hora.
