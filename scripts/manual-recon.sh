#!/usr/bin/env bash
# Recon manual completo — roda dentro do container Kali
# docker exec -it lab-kali bash -c "bash /opt/scripts/manual-recon.sh"
TARGET_URL="${TARGET_URL:-http://juiceshop:3000}"
OUT="/opt/deliverables/manual-recon"; mkdir -p "$OUT"
echo "═══ Recon manual: $TARGET_URL ═══"

echo "[1/6] Fingerprint..."
whatweb -a 3 "$TARGET_URL" | tee "$OUT/whatweb.txt"

echo "[2/6] Headers de segurança..."
curl -sI "$TARGET_URL" | grep -iE "(x-frame|x-xss|content-security|strict-transport|x-content-type|referrer|permissions)" | tee "$OUT/headers.txt"
for h in "X-Frame-Options" "Content-Security-Policy" "Strict-Transport-Security" "X-Content-Type-Options"; do
  grep -qi "$h" "$OUT/headers.txt" || echo "  ❌ AUSENTE: $h"
done

echo "[3/6] Fuzzing de diretórios..."
ffuf -u "${TARGET_URL}/FUZZ" -w /usr/share/wordlists/dirb/common.txt \
  -mc 200,201,301,302,403 -c -t 20 -o "$OUT/ffuf.json" -of json 2>&1 | tail -10

echo "[4/6] API discovery..."
curl -s "${TARGET_URL}/api-docs" 2>/dev/null | python3 -m json.tool 2>/dev/null | grep '"path"' | sort -u | tee "$OUT/api-endpoints.txt" || echo "(sem spec OpenAPI)"

echo "[5/6] SQLMap no endpoint de busca..."
sqlmap -u "${TARGET_URL}/rest/products/search?q=test" --batch --level=2 --risk=1 \
  --dbms=sqlite --output-dir="$OUT/sqlmap" 2>&1 | grep -E "(parameter|injection|payload|Database|Table)" | tee "$OUT/sqlmap-summary.txt"

echo "[6/6] Nikto..."
nikto -h "$TARGET_URL" -output "$OUT/nikto.txt" -Format txt 2>&1 | tail -15

echo "═══ Resultados em: $OUT/ ═══"
ls -lh "$OUT/"
