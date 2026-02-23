# EconomizaBR - Checklist para Produção em Larga Escala

> Status atual: **produto funcional, infra precisa de hardening**.
> Estimativa total: **4-6 semanas** (1-2 devs).

---

## MUST HAVE (Bloqueia o launch)

### 1. Nginx + SSL/TLS
- [ ] Descomentar e configurar Nginx no `docker-compose.prod.yml`
- [ ] Certificado SSL (Let's Encrypt com Certbot ou Cloudflare)
- [ ] Redirect HTTP → HTTPS
- [ ] Headers de segurança (HSTS, X-Frame-Options, X-Content-Type-Options)
- [ ] TLS 1.2+ mínimo

**Onde**: `backend/docker-compose.prod.yml` (linhas 111-125 comentadas)

### 2. Backup do PostgreSQL
- [ ] Script de backup automatizado (pg_dump diário)
- [ ] Armazenamento externo (S3, GCS, ou servidor separado)
- [ ] Retenção: 7 dias diário + 4 semanas semanal
- [ ] WAL archiving para point-in-time recovery
- [ ] Teste de restore mensal documentado

**Onde**: criar `backend/scripts/backup.sh` + cron no docker-compose

### 3. Gerenciamento de Secrets
- [ ] Firebase credentials fora do repo (AWS Secrets Manager, Vault, ou variável de ambiente `FIREBASE_CREDENTIALS_JSON`)
- [ ] SECRET_KEY gerada com `openssl rand -hex 32` (nunca commitada)
- [ ] Criar `.env.production.example` com todas as variáveis necessárias
- [ ] Verificar `.gitignore` inclui `firebase-admin-sdk.json`, `*.pem`, `.env`

**Onde**: `backend/app/config.py`, `backend/.env`

### 4. CI/CD Pipeline
- [ ] GitHub Actions: lint (flake8 + dart analyze)
- [ ] GitHub Actions: testes (pytest + flutter test)
- [ ] GitHub Actions: build Docker image + push para registry
- [ ] Deploy automático para staging
- [ ] Deploy manual (com aprovação) para produção
- [ ] Security scanning (Trivy para container, Snyk para deps)

**Onde**: criar `.github/workflows/ci.yml`

### 5. Monitoramento e Alertas
- [ ] Prometheus para métricas (requests/s, latência, erros)
- [ ] Grafana para dashboards
- [ ] Alertas: CPU >80%, RAM >85%, latência >2s, error rate >1%
- [ ] Uptime monitoring externo (UptimeRobot, Pingdom)
- [ ] Métricas de negócio: preços/dia, usuários ativos, votos

**Onde**: adicionar serviços no `docker-compose.prod.yml`

### 6. Logging Estruturado
- [ ] JSON logging (timestamp, request_id, user_id, endpoint, duration)
- [ ] Rotação de logs (diário, max 500MB)
- [ ] Agregação centralizada (Loki/Grafana, ELK, ou CloudWatch)
- [ ] Request ID (X-Request-ID) para correlação
- [ ] Error tracking (Sentry)

**Onde**: `backend/app/main.py` (middleware de logging)

### 7. Build de Produção do App
- [ ] Android: gerar release keystore (`keytool -genkey ...`)
- [ ] Android: configurar signing em `android/app/build.gradle.kts` (linha 36 tem TODO)
- [ ] iOS: certificates + provisioning profiles no Apple Developer
- [ ] Build com: `flutter build apk --dart-define=API_BASE_URL=https://api.economizabr.com/api/v1`
- [ ] Testar APK release em device físico
- [ ] Publicar na Play Store (AAB) e App Store

**Onde**: `android/app/build.gradle.kts`, Xcode

### 8. CORS de Produção
- [ ] Trocar `CORS_ORIGINS=*` por domínios específicos no `.env` de produção
- [ ] Exemplo: `CORS_ORIGINS=https://app.economizabr.com,https://economizabr.com`

**Onde**: `backend/.env` → variável `CORS_ORIGINS`

---

## SHOULD HAVE (Importante para escala)

### 9. Redis (Cache)
- [ ] Adicionar Redis no docker-compose
- [ ] Cache de `_get_city_avg_by_product()` (TTL: 5 min)
- [ ] Cache de resultados de `/nearby` por bounding box (TTL: 1 min)
- [ ] Cache de cidades adjacentes (estático, sem TTL)
- [ ] Invalidação ao criar/votar preço

**Impacto**: reduz carga no PostgreSQL em ~70% para queries repetidas

### 10. Testes de Carga
- [ ] k6 ou JMeter: simular 1000 usuários concorrentes
- [ ] Identificar gargalos (DB, CPU, memória)
- [ ] Tunar `pool_size`, `max_overflow`, workers do Gunicorn
- [ ] Documentar capacidade: "X requests/s com Y recursos"

**Meta**: suportar 50K usuários simultâneos (Brasília)

### 11. Cobertura de Testes
- [ ] Backend: mínimo 70% cobertura (`pytest --cov`)
- [ ] Testes de integração com PostgreSQL real (não SQLite)
- [ ] Testes dos endpoints de votação (confirm/reject)
- [ ] Testes de cross-validation de preços
- [ ] Flutter: widget tests para PriceSourceBadge, PriceVoteButtons

**Atual**: 30 testes unitários passando, sem testes de integração

### 12. Otimização de Queries
- [ ] Índice composto `(product_id, supermarket_id, date)` em prices
- [ ] Índice `(source, is_suspicious, date)` para queries de qualidade
- [ ] EXPLAIN ANALYZE nas queries mais pesadas
- [ ] Considerar materialized views para médias por cidade

### 13. LGPD (Lei Geral de Proteção de Dados)
- [ ] Política de privacidade no app
- [ ] Endpoint para exportação de dados do usuário
- [ ] Endpoint para exclusão de conta (direito ao esquecimento)
- [ ] Consentimento explícito para coleta de localização
- [ ] Documentar quais dados são coletados e por quê

---

## NICE TO HAVE (Otimizações)

### 14. CDN para Assets
- [ ] Cloudflare ou similar para imagens de produtos
- [ ] Cache de assets estáticos

### 15. Feature Flags
- [ ] LaunchDarkly ou Unleash para rollout gradual
- [ ] Kill switch para features problemáticas

### 16. Infrastructure as Code
- [ ] Terraform para AWS/GCP/Azure
- [ ] Reproduzir infra com 1 comando

### 17. Observabilidade Avançada
- [ ] Distributed tracing (Jaeger/Zipkin)
- [ ] Custom metrics de negócio no Prometheus
- [ ] Dashboard de qualidade de dados (% preços suspeitos, votos/dia)

### 18. Mais Cidades e Dados
- [ ] Expandir `adjacent_cities.py` (atualmente ~15 regiões metropolitanas)
- [ ] Seed data para todas as capitais
- [ ] Integração com APIs de preços (Procon, Open Food Facts)

---

## Cobertura Geográfica Atual

| Região | Cidades mapeadas | Seed data |
|--------|:---:|:---:|
| Brasília/DF + Entorno | 11 | Cidade Ocidental |
| São Paulo | 15 | 25 mercados |
| Rio de Janeiro | 6 | - |
| Belo Horizonte | 6 | - |
| Curitiba | 5 | - |
| Goiânia | 4 | - |
| Porto Alegre | 7 | - |
| Recife | 4 | - |
| Salvador | 3 | - |
| Santos/Baixada | 4 | - |
| Campinas | 5 | - |

**Total**: ~70 cidades mapeadas, 2 com seed data.
Novas cidades são descobertas automaticamente via Overpass/OSM quando um usuário busca.

---

## Arquitetura Atual (o que já funciona)

```
Flutter App (Dart)
    ↓ HTTPS (precisa configurar)
FastAPI (Python) + Gunicorn (4 workers)
    ↓ SQLAlchemy (pool_size=20, max_overflow=40)
PostgreSQL
    ↓ Alembic (6 migrations)
Docker Compose (dev + prod)
```

**O que já está implementado:**
- [x] Auth com Firebase (Google, Apple, email)
- [x] CRUD de preços com validação anti-sabotagem
- [x] Cross-validation (manual vs NFC-e)
- [x] Votação comunitária (confirm/reject com gamificação)
- [x] Freshness de preços (fresh/recent/aging/stale)
- [x] Média ponderada por confidence_score
- [x] Badges de fonte + botões de voto no Flutter
- [x] Rate limiting (slowapi)
- [x] Connection pooling otimizado
- [x] Error handler global
- [x] Health check com verificação de DB
- [x] Bounding box pre-filter para queries geo
- [x] Precisão financeira (Numeric 10,2)
- [x] Validação de preço (>0, <100.000)
- [x] Transações atômicas

---

## Roadmap Sugerido

| Semana | Foco | Itens |
|--------|------|-------|
| 1 | Infra crítica | Nginx+SSL, Backup, Secrets, CORS prod |
| 2 | CI/CD + Security | GitHub Actions, keystore Android, LGPD básico |
| 3 | Observabilidade | Logging JSON, Prometheus, Grafana, Sentry |
| 4 | Performance | Redis, load test, tuning de queries |
| 5 | QA + Staging | Testes integração, staging deploy, smoke tests |
| 6 | Launch | Play Store, App Store, monitoramento ativo |
