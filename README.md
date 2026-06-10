# 🏠 Homelab Orchestration & State

Este repositório contém a orquestração, as configurações do Docker Compose e os scripts de gerenciamento do seu Homelab pessoal rodando em um servidor Linux Ubuntu Desktop.

Ele foi projetado para ser modular, versionável no Git de forma segura (sem vazar chaves ou dados pesados) e facilmente replicável em outra máquina.

---

## 📂 Estrutura do Repositório

```text
homelab/
├── .context/             # Documentação e arquivos de estado legíveis por humanos e AIs
│   ├── README.md         # Detalhamento técnico da infraestrutura e portas
│   ├── CHANGELOG.md      # Registro histórico de alterações
│   └── services.json     # Estado estruturado dos serviços (JSON)
├── backups/              # Destino local de backups comprimidos (ignorado no Git)
├── configs/              # Configurações globais (ignorado no Git)
├── logs/                 # Logs de execução de scripts e backups (ignorado no Git)
├── services/             # Diretórios individuais de cada serviço Docker Compose
│   ├── code-server/      # IDE VS Code baseada na web
│   ├── heimdall/         # Dashboard de atalhos rápidos
│   ├── minio/            # Armazenamento de objetos S3
│   ├── n8n/              # N8N + Evolution API + Postgres + Redis
│   ├── netdata/          # Monitoramento de hardware e métricas do host
│   ├── nextcloud/        # Nuvem de arquivos pessoal
│   ├── nginx-proxy-manager/ # Proxy reverso e gerenciador SSL
│   ├── uptime-kuma/      # Monitoramento de status de serviços
│   ├── watchtower/       # Atualizador automático de contêineres
│   └── docker-compose.yml # Dashboard Homarr (rodando na raiz de services)
├── stacks/               # Modelos e stacks gerenciadas via Portainer
│   └── template.yml      # Arquivo de template padrão
├── volumes/              # Volumes de desenvolvimento/testes locais (ignorado no Git)
├── .gitignore            # Filtros do Git para evitar upload de credenciais/dados pesados
├── backup.sh             # Script de automação de backup completo
└── setup.sh              # Script de gerenciamento de inicialização do Homelab
```

---

## 🚀 Como Inicializar e Gerenciar (setup.sh)

Criamos um script utilitário chamado [setup.sh](file:///home/cf/homelab/setup.sh) para facilitar a inicialização de todos os serviços na ordem correta, garantindo que as redes Docker externas existam antes do início.

### Comandos Disponíveis:
*   **Inicializar redes necessárias**:
    ```bash
    ./setup.sh init
    ```
*   **Subir todos os serviços (na ordem correta)**:
    ```bash
    ./setup.sh up
    ```
*   **Parar todos os serviços**:
    ```bash
    ./setup.sh down
    ```
*   **Visualizar o status dos contêineres**:
    ```bash
    ./setup.sh status
    ```

---

## 🛡️ Rotina de Backup (backup.sh)

O script [backup.sh](file:///home/cf/homelab/backup.sh) realiza uma cópia de segurança completa do estado do Homelab sem corromper arquivos ativos.

### O que é incluído no backup:
1.  **Dumps de Banco de Dados**:
    *   Dump completo do PostgreSQL (n8n e Evolution API).
    *   Dump completo do MariaDB (Nextcloud).
2.  **Configurações Locais**: Arquivos de dados do Nginx Proxy Manager, certificados do Let's Encrypt, configurações do Uptime Kuma, Heimdall, extensões do Code-server e painel do Homarr.
3.  **Volumes Docker Nomeados**: Backup consistente de volumes nomeados (como arquivos salvos no Nextcloud e banco do Portainer) utilizando contêineres temporários.

### Como executar manualmente:
```bash
./backup.sh
```
O arquivo consolidado será salvo como `/home/cf/homelab/backups/homelab_backup_YYYYMMDD_HHMMSS.tar.gz`.

### Como automatizar semanalmente (via Cron):
1.  Abra o crontab do seu usuário:
    ```bash
    crontab -e
    ```
2.  Adicione a linha abaixo para executar o backup todo domingo às 3h da manhã:
    ```cron
    0 3 * * 0 /home/cf/homelab/backup.sh > /dev/null 2>&1
    ```

### Sincronização externa (Google Drive / Syncthing):
*   **Google Drive**: Instale o `rclone`, configure um remote chamado `gdrive` e adicione o comando `rclone sync /home/cf/homelab/backups gdrive:homelab_backups` ao final do script de backup.
*   **Syncthing**: Como você tem a stack do Syncthing ativa, basta compartilhar a pasta local `backups/` com outro dispositivo (seu notebook pessoal, por exemplo) para ter cópias físicas automáticas em tempo real.

---

## 🧠 Como Usar o Contexto (`.context/`) com IAs

A pasta `.context/` foi criada especificamente para **guardar o entendimento do Homelab**. Ela funciona como uma "memória RAM" de longo prazo para assistentes de inteligência artificial (como Gemini, Claude, ChatGPT, Cursor, Copilot, etc.).

### 💡 Como alimentar outras AIs com este contexto:
Sempre que iniciar uma nova conversa com qualquer IA para falar sobre seu Homelab ou criar um novo projeto nele, **forneça ou anexe os seguintes arquivos no primeiro prompt**:
1.  **[.context/README.md](file:///home/cf/homelab/.context/README.md)**: Dá à IA a tabela exata de quais portas estão expostas, volumes mapeados e o status da infraestrutura.
2.  **[.context/services.json](file:///home/cf/homelab/.context/services.json)**: Permite que a IA analise a arquitetura de forma programática.

> **Exemplo de prompt inicial para outras AIs:**
> *"Olá! Quero que me ajude a configurar um novo serviço no meu homelab. Para contextualizar você sobre tudo o que já tenho instalado, quais portas estão em uso e onde estão os arquivos, estou anexando os arquivos `.context/README.md` e `.context/services.json` do meu projeto. Por favor, leia-os antes de sugerir qualquer alteração."*

### ⚠️ Regra de Manutenção do Contexto:
Sempre que você ou uma IA fizer alterações estruturais no homelab (mudar portas, adicionar containers, alterar caminhos de volumes):
1.  Atualize o arquivo [.context/services.json](file:///home/cf/homelab/.context/services.json).
2.  Atualize a tabela em [.context/README.md](file:///home/cf/homelab/.context/README.md).
3.  Registre a alteração detalhadamente no [.context/CHANGELOG.md](file:///home/cf/homelab/.context/CHANGELOG.md).
