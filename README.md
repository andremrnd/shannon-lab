# Shannon AI Pentesting Lab

Lab prático de pentest com IA — BaseTI / ESR  
Integra o [Shannon](https://github.com/KeygraphHQ/shannon) (Claude Agent SDK) com alvos OWASP.

## Início rápido

```bash
./setup.sh          # sobe infra, clona alvos, aguarda health checks
./run-shannon.sh juiceshop   # análise autônoma completa
```

## Alvos

| Alvo | URL | Stack |
|------|-----|-------|
| OWASP Juice Shop | http://localhost:3000 | Node.js + Angular |
| WebGoat | http://localhost:8080/WebGoat | Java Spring Boot |
| DVWA | http://localhost:8081 | PHP |
| Temporal UI | http://localhost:8233 | monitor de fases |

## Exercícios manuais (dentro do container Kali)

```bash
docker exec -it lab-kali bash

bash /opt/scripts/manual-recon.sh   # recon completo
bash /opt/scripts/jwt-attack.sh     # JWT none-algorithm (A07)
bash /opt/scripts/sqli-exercise.sh  # SQL Injection (A03)
bash /opt/scripts/idor-exercise.sh  # IDOR / BOLA (A01)
```

## Requisitos

- Docker 24+ com Docker Compose v2
- `ANTHROPIC_API_KEY` no arquivo `.env`
- RAM: 8 GB mínimo / 16 GB recomendado
- Custo estimado por run: USD 30–60

## Guia completo

Ver [docs/LAB-GUIDE.md](docs/LAB-GUIDE.md)

---

*BaseTI — [www.basetic.com.br](https://www.basetic.com.br)*  
*⚠️ Use apenas em ambientes isolados e com autorização.*
