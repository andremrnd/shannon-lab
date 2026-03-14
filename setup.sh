#!/usr/bin/env bash
set -euo pipefail
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'
info()    { echo -e "${CYAN}[INFO]${RESET} $*"; }
success() { echo -e "${GREEN}[OK]${RESET}  $*"; }
warn()    { echo -e "${YELLOW}[WARN]${RESET} $*"; }
error()   { echo -e "${RED}[ERR]${RESET}  $*"; exit 1; }

echo -e "${BOLD}Shannon Lab — Setup${RESET}"

command -v docker >/dev/null 2>&1 || error "Docker não encontrado."
docker compose version >/dev/null 2>&1 || error "Docker Compose v2 não encontrado."
success "Docker OK"

if [[ ! -f .env ]]; then
  cp .env.example .env
  warn "⚠️  Edite o .env e adicione sua ANTHROPIC_API_KEY antes de rodar o Shannon"
else
  success ".env já existe"
fi

source .env 2>/dev/null || true
if [[ -z "${ANTHROPIC_API_KEY:-}" ]] || [[ "$ANTHROPIC_API_KEY" == "sk-ant-SUBSTITUA-AQUI" ]]; then
  warn "⚠️  ANTHROPIC_API_KEY não configurada — Shannon não vai funcionar sem ela."
fi

if [[ ! -d repos/juice-shop/.git ]]; then
  info "Clonando OWASP Juice Shop (código-fonte para o Shannon)..."
  git clone --depth=1 https://github.com/juice-shop/juice-shop.git repos/juice-shop
  success "repos/juice-shop/ clonado"
else
  success "repos/juice-shop/ já existe"
fi

if [[ ! -d repos/webgoat/.git ]]; then
  info "Clonando WebGoat..."
  git clone --depth=1 https://github.com/WebGoat/WebGoat.git repos/webgoat
  success "repos/webgoat/ clonado"
else
  success "repos/webgoat/ já existe"
fi

info "Subindo containers..."
docker compose up -d juiceshop webgoat dvwa dvwa-db temporal temporal-ui kali

info "Aguardando Juice Shop..."
TIMEOUT=120; ELAPSED=0
until curl -sf http://localhost:3000 >/dev/null 2>&1; do
  sleep 3; ELAPSED=$((ELAPSED+3)); echo -n "."
  [[ $ELAPSED -gt $TIMEOUT ]] && error "Juice Shop não subiu em ${TIMEOUT}s."
done; echo ""
success "Juice Shop → http://localhost:3000"

info "Aguardando WebGoat (pode demorar ~60s)..."
ELAPSED=0
until curl -sf http://localhost:8080/WebGoat >/dev/null 2>&1; do
  sleep 5; ELAPSED=$((ELAPSED+5)); echo -n "."
  [[ $ELAPSED -gt 180 ]] && { warn "WebGoat ainda inicializando — tente em alguns segundos."; break; }
done; echo ""
success "WebGoat → http://localhost:8080/WebGoat"

echo ""
echo -e "${BOLD}════════════════════════════════════════════${RESET}"
echo -e "${GREEN}  Lab pronto!${RESET}"
echo ""
echo -e "  🧃 Juice Shop  → ${CYAN}http://localhost:3000${RESET}"
echo -e "  🐐 WebGoat     → ${CYAN}http://localhost:8080/WebGoat${RESET}  (guest/guest)"
echo -e "  💀 DVWA        → ${CYAN}http://localhost:8081${RESET}           (admin/password)"
echo -e "  ⏱  Temporal   → ${CYAN}http://localhost:8233${RESET}"
echo ""
echo -e "  Para rodar o Shannon:"
echo -e "  ${YELLOW}./run-shannon.sh juiceshop${RESET}"
echo -e "  ${YELLOW}./run-shannon.sh webgoat${RESET}"
echo ""
echo -e "  Kali manual:"
echo -e "  ${YELLOW}docker exec -it lab-kali bash${RESET}"
echo -e "${BOLD}════════════════════════════════════════════${RESET}"
