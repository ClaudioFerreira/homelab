#!/usr/bin/env bash

# Script de Backup Automático do Homelab (backup.sh)
# Realiza dumps de bancos de dados, comprime pastas de configs e volumes docker
# Mantém histórico local de 28 dias e permite sincronizar com a nuvem

set -euo pipefail

# Configurações
HOMELAB_DIR="/home/cf/homelab"
BACKUP_DIR="$HOMELAB_DIR/backups"
LOG_DIR="$HOMELAB_DIR/logs"
DATE=$(date +"%Y%m%d_%H%M%S")
TEMP_BACKUP_NAME="homelab_temp_$DATE"
TEMP_DIR="/tmp/$TEMP_BACKUP_NAME"
RETENTION_DAYS=28

# Garantir que as pastas existam
mkdir -p "$BACKUP_DIR"
mkdir -p "$LOG_DIR"
mkdir -p "$TEMP_DIR"

# Redirecionar logs
LOG_FILE="$LOG_DIR/backup_$DATE.log"
exec > >(tee -i "$LOG_FILE") 2>&1

echo "========================================="
echo "Iniciando Backup do Homelab em: $(date)"
echo "========================================="

# 1. Dumps de Bancos de Dados
echo "[1/4] Realizando dumps dos bancos de dados..."

# Postgres (N8N e Evolution API)
if docker ps --format '{{.Names}}' | grep -q "^postgres$"; then
    echo " -> Realizando dump do PostgreSQL..."
    docker exec postgres pg_dumpall -U evolution > "$TEMP_DIR/n8n_postgres_all.sql"
    echo " -> Dump do PostgreSQL concluído."
else
    echo " -> [AVISO] PostgreSQL não está rodando. Pulando dump."
fi

# MariaDB (Nextcloud)
if docker ps --format '{{.Names}}' | grep -q "^nextcloud-db-1$"; then
    echo " -> Realizando dump do MariaDB (Nextcloud)..."
    docker exec nextcloud-db-1 mariadb-dump -u nextcloud -psenha-forte nextcloud > "$TEMP_DIR/nextcloud_mariadb.sql"
    echo " -> Dump do MariaDB concluído."
else
    echo " -> [AVISO] MariaDB (Nextcloud) não está rodando. Pulando dump."
fi


# 2. Backup de Pastas Locais de Configuração
echo "[2/4] Compactando diretórios de configurações locais..."
mkdir -p "$TEMP_DIR/local_configs"

declare -A LOCAL_DIRS=(
    ["nginx-proxy-manager"]="$HOMELAB_DIR/services/nginx-proxy-manager/data"
    ["letsencrypt"]="$HOMELAB_DIR/services/nginx-proxy-manager/letsencrypt"
    ["uptime-kuma"]="$HOMELAB_DIR/services/uptime-kuma/data"
    ["heimdall"]="$HOMELAB_DIR/services/heimdall/config"
    ["code-server"]="$HOMELAB_DIR/services/code-server/config"
    ["homarr"]="$HOMELAB_DIR/services/homarr/config"
)

for name in "${!LOCAL_DIRS[@]}"; do
    path="${LOCAL_DIRS[$name]}"
    if [ -d "$path" ]; then
        echo " -> Compactando pasta: $name via Docker..."
        docker run --rm \
            -v "$path":/src_data:ro \
            -v "$TEMP_DIR/local_configs":/backup_dest \
            alpine tar -czf /backup_dest/"$name".tar.gz --exclude="*.sock" -C /src_data .
    else
        echo " -> [AVISO] Pasta local $name não encontrada em $path. Pulando."
    fi
done


# 3. Backup de Volumes Docker Nomeados (Arquivos/Uploads)
echo "[3/4] Arquivando volumes Docker nomeados..."
mkdir -p "$TEMP_DIR/docker_volumes"

VOLUMES_TO_BACKUP=(
    "nextcloud_nextcloud"
    "n8n_evolution_data"
    "n8n_evolution_store"
    "n8n_n8n_data"
    "portainer_data"
)

for vol in "${VOLUMES_TO_BACKUP[@]}"; do
    if docker volume inspect "$vol" &>/dev/null; then
        echo " -> Copiando volume nomeado: $vol"
        # Usamos um container alpine temporário para ler o volume e zipar diretamente para a pasta temporária
        docker run --rm \
            -v "$vol":/volume_data:ro \
            -v "$TEMP_DIR/docker_volumes":/backup_dest \
            alpine tar -czf /backup_dest/"$vol".tar.gz -C /volume_data .
    else
        echo " -> [AVISO] Volume Docker $vol não encontrado no host. Pulando."
    fi
done


# 4. Criação do Pacote Final e Limpeza
echo "[4/4] Criando pacote final de backup..."
FINAL_ARCHIVE="$BACKUP_DIR/homelab_backup_$DATE.tar.gz"
tar -czf "$FINAL_ARCHIVE" -C "$TEMP_DIR" .
rm -rf "$TEMP_DIR"

echo " -> Backup compactado criado em: $FINAL_ARCHIVE"
echo " -> Tamanho do arquivo: $(du -sh "$FINAL_ARCHIVE" | cut -f1)"

# 5. Rotação de Backups (Exclusão de arquivos antigos)
echo "Limpando backups locais com mais de $RETENTION_DAYS dias..."
find "$BACKUP_DIR" -name "homelab_backup_*.tar.gz" -mtime +$RETENTION_DAYS -exec rm -f {} \;
find "$LOG_DIR" -name "backup_*.log" -mtime +$RETENTION_DAYS -exec rm -f {} \;
echo " -> Rotação concluída."

# 6. Sincronização com Nuvem (Exemplo/Instruções)
echo "========================================="
echo "Dica para Sincronização em Nuvem (Google Drive):"
echo "Para sincronizar automaticamente com o GDrive, você pode instalar o 'rclone',"
echo "configurar um remote chamado 'gdrive' e rodar o seguinte comando ao final deste script:"
echo "  rclone sync $BACKUP_DIR gdrive:homelab_backups --log-file=$LOG_DIR/rclone.log"
echo "========================================="
echo "Backup finalizado com SUCESSO em: $(date)"
echo "========================================="
