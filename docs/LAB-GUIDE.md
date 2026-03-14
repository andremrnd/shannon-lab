# Shannon Lab — Guia de Módulos

> Guia completo com 5 módulos progressivos de 2h cada.
> Veja README.md para início rápido.

## Módulos

| # | Tema | Duração |
|---|------|---------|
| 1 | Recon manual: whatweb, ffuf, nikto, sqlmap | 2h |
| 2 | Shannon ao vivo: 5 fases + análise do relatório | 2–4h |
| 3 | Exercícios: JWT Attack, SQLi, IDOR | 2h |
| 4 | Comparação Shannon vs manual | 1h |
| 5 | WebGoat: Java deserialization, XXE, Actuator | 2h |

## Módulo 1 — Recon Manual

```bash
docker exec -it lab-kali bash
bash /opt/scripts/manual-recon.sh
```

## Módulo 2 — Shannon

```bash
./run-shannon.sh juiceshop
# Monitore: http://localhost:8233
```

Fases do Shannon:
1. **Pre-Recon** — lê o código-fonte + nmap/subfinder
2. **Recon** — browser automation via Playwright, mapeia endpoints
3. **Vuln Analysis** — 5 agentes paralelos: injection, xss, auth, authz, ssrf
4. **Exploitation** — PoC real para cada finding confirmado
5. **Reporting** — Markdown com CVSS, impacto, PoC e remediação

## Módulo 3 — Exercícios

```bash
# JWT None-Algorithm Attack (A07)
bash /opt/scripts/jwt-attack.sh

# SQL Injection bypass + sqlmap (A03)
bash /opt/scripts/sqli-exercise.sh

# IDOR — enumeração de usuários (A01)
bash /opt/scripts/idor-exercise.sh
```

## Módulo 4 — Shannon vs Manual

| Critério | Manual | Shannon |
|----------|--------|---------|
| Tempo | Dias | 1–2h |
| Cobertura de código | Parcial | Total (white-box) |
| PoC automático | Não | Sim |
| Lógica de negócio | Sim | Limitado |
| Custo | Alto (horas) | USD 50/run |

## Módulo 5 — WebGoat (Java/Spring Boot)

```bash
./run-shannon.sh webgoat
```

Focos específicos:
- PreparedStatement vs concatenação
- JWT HS256 → none algorithm
- XXE com entidade externa
- Spring Actuator exposure (/actuator/env)
- Java deserialization gadget chains
