#!/usr/bin/env bash

# Script de Automação do Homelab (setup.sh)
# Permite gerenciar, inicializar e verificar o status de todos os serviços

set -euo pipefail

# Cores para output
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # Sem Cor

HOMELAB_DIR="/home/cf/homelab"

# Lista ordenada de serviços (caminhos dos diretórios contendo docker-compose.yml)
# O NPM (Proxy) e serviços de infraestrutura sobem primeiro
SERVICES=(
    "services/nginx-proxy-manager"
    "services/netdata"
    "services/uptime-kuma"
    "services/minio"
    "services/nextcloud"
    "services/n8n"
    "services/code-server"
    "services/heimdall"
    "services" # Homarr (docker-compose na raiz de services)
)

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[OK]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[ATENÇÃO]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERRO]${NC} $1"
}

# Verifica se o Docker e Docker Compose estão instalados
check_dependencies() {
    log_info "Verificando dependências do sistema..."
    if ! command -v docker &> /dev/null; then
        log_error "Docker não está instalado. Por favor, instale o Docker primeiro."
        exit 1
    fi
    if ! docker compose version &> /dev/null; then
        log_error "Docker Compose V2 não está instalado. Por favor, instale o plugin docker-compose."
        exit 1
    fi
    log_success "Dependências verificadas com sucesso!"
}

# Cria redes externas caso não existam
init_networks() {
    log_info "Verificando redes Docker externas necessárias..."
    for net in "proxy" "internal"; do
        if ! docker network inspect "$net" &> /dev/null; then
            log_info "Criando rede docker externa: $net"
            docker network create "$net"
            log_success "Rede $net criada."
        else
            log_success "Rede $net já existe."
        fi
    done
}

# Inicializa todos os contêineres na ordem correta
start_services() {
    log_info "Iniciando todos os serviços do Homelab..."
    init_networks
    for service in "${SERVICES[@]}"; do
        echo -e "\n----------------------------------------"
        log_info "Iniciando serviço em: $service"
        (cd "$HOMELAB_DIR/$service" && docker compose up -d)
    done
    echo -e "----------------------------------------"
    log_success "Todos os serviços foram iniciados!"
}

# Para todos os contêineres
stop_services() {
    log_info "Parando todos os serviços do Homelab..."
    # Para na ordem reversa para desligar dependentes primeiro
    for ((i=${#SERVICES[@]}-1; i>=0; i--)); do
        service="${SERVICES[i]}"
        echo -e "\n----------------------------------------"
        log_info "Parando serviço em: $service"
        (cd "$HOMELAB_DIR/$service" && docker compose down)
    done
    echo -e "----------------------------------------"
    log_success "Todos os serviços foram parados!"
}

# Mostra o status geral dos contêineres do homelab
status_services() {
    log_info "Status dos contêineres ativos:"
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}

usage() {
    echo "Uso: $0 {init|up|down|status}"
    echo "  init   : Instala redes Docker necessárias"
    echo "  up     : Inicia todos os serviços na ordem correta"
    echo "  down   : Para e remove todos os containers dos serviços"
    echo "  status : Exibe o status atual de execução de todos os contêineres"
    exit 1
}

# Main
if [ $# -lt 1 ]; then
    usage
fi

check_dependencies

case "$1" in
    init)
        init_networks
        ;;
    up)
        start_services
        ;;
    down)
        stop_services
        ;;
    status)
        status_services
        ;;
    *)
        usage
        ;;
esac
