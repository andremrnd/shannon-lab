#!/usr/bin/env bash
set -euo pipefail
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

TARGET="${1:-juiceshop}"

case "$TARGET" in
  juiceshop)
    URL="http://juiceshop:3000"; REPO="juice-shop"
    CONFIG="./configs/juiceshop.yaml"; WORKSPACE="juiceshop-lab" ;;
  webgoat)
    URL="http://webgoat:8080/WebGoat"; REPO="webgoat"
    CONFIG="./configs/webgoat.yaml"; WORKSPACE="webgoat-lab" ;;
  dvwa)
    URL="http://dvwa:80"; REPO=""; CONFIG=""; WORKSPACE="dvwa-lab" ;;
  *)
    echo -e "${RED}[ERR]${RESET} Alvo inválido: $TARGET | Opções: juiceshop | webgoat | dvwa"
    exit 1 ;;
esac

source .env 2>/dev/null || true
if [[ -z "${ANTHROPIC_API_KEY:-}" ]] || [[ "$ANTHROPIC_API_KEY" == "sk-ant-SUBSTITUA-AQUI" ]]; then
  echo -e "${RED}[ERR]${RESET} Configure ANTHROPIC_API_KEY no arquivo .env"
  exit 1
fi

if ! curl -sf "$URL" --connect-timeout 5 >/dev/null 2>&1; then
  echo -e "${YELLOW}[!]${RESET} Alvo $URL não responde. Execute ./setup.sh primeiro."
  exit 1
fi

echo -e "${BOLD}[Shannon]${RESET} Alvo: ${CYAN}$TARGET${RESET} | URL: $URL"
echo -e "${YELLOW}  Custo estimado: USD 30–60 | Monitor: http://localhost:8233${RESET}"
echo ""

CMD="./shannon start URL=$URL REPO=$REPO WORKSPACE=$WORKSPACE"
[[ -n "$CONFIG" ]] && CMD="$CMD CONFIG=$CONFIG"
[[ "${DEMO:-false}" == "true" ]] && CMD="$CMD EXPLOITATION=false"

echo -e "${GREEN}[Shannon]${RESET} Executando: $CMD"
docker compose --profile shannon run --rm shannon bash -c \
  "$CMD & SPID=\$! ; ./shannon logs & wait \$SPID"

echo ""
echo -e "${GREEN}[OK]${RESET} Relatórios em: ${CYAN}./deliverables/${TARGET}/${RESET}"
ls -1 "./deliverables/${TARGET}/" 2>/dev/null | sed 's/^/  - /' || true
