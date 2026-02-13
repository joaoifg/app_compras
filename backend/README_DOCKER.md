# 🐳 Guia Docker - EconomizaBR Backend

## 📋 Índice

- [Pré-requisitos](#pré-requisitos)
- [Desenvolvimento](#desenvolvimento)
- [Produção](#produção)
- [Comandos Úteis](#comandos-úteis)
- [Troubleshooting](#troubleshooting)

---

## Pré-requisitos

- Docker 20.10+
- Docker Compose 2.0+
- Arquivo `.env` configurado (veja `.env.example`)

---

## Desenvolvimento

### 🚀 Iniciar Ambiente de Desenvolvimento

```bash
cd backend

# 1. Criar arquivo .env (copie de .env.example e configure)
cp .env.example .env
# Edite .env com suas configurações

# 2. Iniciar serviços
docker-compose up -d

# 3. Executar migrations
docker-compose exec api alembic upgrade head

# 4. Ver logs
docker-compose logs -f api
```

### 📝 Características do Ambiente de Desenvolvimento

- ✅ Hot-reload ativado (mudanças no código são refletidas automaticamente)
- ✅ Código montado como volume (edição direta)
- ✅ Debug mode ativado
- ✅ Logs detalhados
- ✅ PostgreSQL exposto na porta 5432

### 🔧 Comandos de Desenvolvimento

```bash
# Parar serviços
docker-compose down

# Parar e remover volumes (CUIDADO: apaga dados do banco)
docker-compose down -v

# Rebuild da imagem
docker-compose build --no-cache

# Executar comandos no container
docker-compose exec api alembic upgrade head
docker-compose exec api python -m pytest
docker-compose exec api bash  # Entrar no container

# Ver logs
docker-compose logs -f api
docker-compose logs -f postgres
```

---

## Produção

### 🚀 Deploy em Produção

```bash
cd backend

# 1. Configure TODAS as variáveis de ambiente
# Crie um arquivo .env.prod com:
# - POSTGRES_USER (obrigatório)
# - POSTGRES_PASSWORD (obrigatório - use senha forte!)
# - POSTGRES_DB (obrigatório)
# - SECRET_KEY (obrigatório - gere com: openssl rand -hex 32)
# - CORS_ORIGINS (obrigatório - especifique domínios exatos)
# - DEBUG=false
# - WORKERS=4 (ou conforme sua necessidade)

# 2. Carregar variáveis de ambiente
export $(cat .env.prod | xargs)

# 3. Build e iniciar
docker-compose -f docker-compose.prod.yml build
docker-compose -f docker-compose.prod.yml up -d

# 4. Verificar status
docker-compose -f docker-compose.prod.yml ps
docker-compose -f docker-compose.prod.yml logs -f
```

### 🔒 Segurança em Produção

**IMPORTANTE: Antes de fazer deploy em produção:**

1. ✅ Gere `SECRET_KEY` forte: `openssl rand -hex 32`
2. ✅ Use senha forte para PostgreSQL
3. ✅ Configure `CORS_ORIGINS` com domínios exatos (não use `*`)
4. ✅ Configure `DEBUG=false`
5. ✅ Não exponha PostgreSQL na porta pública
6. ✅ Use HTTPS (configure nginx ou outro reverse proxy)
7. ✅ Configure backup automático do banco
8. ✅ Monitore logs e métricas

### 📊 Características do Ambiente de Produção

- ✅ Multi-worker com Gunicorn (4 workers por padrão)
- ✅ Sem hot-reload (código na imagem)
- ✅ Health checks configurados
- ✅ Restart automático
- ✅ Limites de recursos (CPU/Memória)
- ✅ PostgreSQL não exposto publicamente
- ✅ Logs em nível INFO

---

## Comandos Úteis

### 🔍 Inspecionar

```bash
# Ver containers rodando
docker-compose ps

# Ver logs
docker-compose logs -f api
docker-compose logs --tail=100 api

# Ver uso de recursos
docker stats

# Inspecionar imagem
docker inspect economizabr_api_dev

# Ver variáveis de ambiente do container
docker-compose exec api env
```

### 🗄️ Banco de Dados

```bash
# Conectar ao PostgreSQL
docker-compose exec postgres psql -U economizabr -d economizabr

# Backup do banco
docker-compose exec postgres pg_dump -U economizabr economizabr > backup.sql

# Restore do banco
docker-compose exec -T postgres psql -U economizabr economizabr < backup.sql

# Ver tamanho do banco
docker-compose exec postgres psql -U economizabr -c "SELECT pg_size_pretty(pg_database_size('economizabr'));"
```

### 🔄 Migrations

```bash
# Criar nova migration
docker-compose exec api alembic revision --autogenerate -m "descrição"

# Aplicar migrations
docker-compose exec api alembic upgrade head

# Reverter última migration
docker-compose exec api alembic downgrade -1

# Ver histórico
docker-compose exec api alembic history
```

### 🧹 Limpeza

```bash
# Remover containers parados
docker-compose down

# Remover containers, volumes e imagens
docker-compose down -v --rmi all

# Limpar sistema Docker (CUIDADO: remove tudo não usado)
docker system prune -a --volumes
```

---

## Troubleshooting

### ❌ Erro: "Port already in use"

```bash
# Verificar qual processo está usando a porta
# Linux/Mac:
lsof -i :8000
# Windows:
netstat -ano | findstr :8000

# Parar o processo ou mudar a porta no docker-compose.yml
```

### ❌ Erro: "Cannot connect to database"

```bash
# Verificar se PostgreSQL está rodando
docker-compose ps postgres

# Ver logs do PostgreSQL
docker-compose logs postgres

# Verificar health check
docker-compose exec postgres pg_isready -U economizabr

# Verificar variáveis de ambiente
docker-compose exec api env | grep DATABASE
```

### ❌ Erro: "Permission denied"

```bash
# Verificar permissões do arquivo .env
chmod 600 .env

# Se usar volumes, verificar permissões
sudo chown -R $USER:$USER .
```

### ❌ Erro: "Image build failed"

```bash
# Rebuild sem cache
docker-compose build --no-cache

# Ver logs detalhados do build
docker-compose build --progress=plain
```

### ❌ Erro: "Health check failed"

```bash
# Verificar se a API está respondendo
curl http://localhost:8000/health

# Ver logs da API
docker-compose logs api

# Verificar se a porta está correta
docker-compose ps
```

### 🔧 Debug Avançado

```bash
# Entrar no container
docker-compose exec api bash

# Testar conexão com banco
docker-compose exec api python -c "from app.database import engine; engine.connect()"

# Verificar variáveis de ambiente
docker-compose exec api python -c "from app.config import settings; print(settings.dict())"
```

---

## 📚 Próximos Passos

- [ ] Configurar CI/CD para build automático
- [ ] Adicionar monitoramento (Prometheus, Grafana)
- [ ] Configurar backup automático do banco
- [ ] Adicionar nginx como reverse proxy
- [ ] Configurar SSL/TLS
- [ ] Implementar logging estruturado
- [ ] Adicionar rate limiting

---

## 🆘 Suporte

Se encontrar problemas:

1. Verifique os logs: `docker-compose logs -f`
2. Verifique a documentação: [docs/DEVOPS_INFRA_ANALISE.md](../docs/DEVOPS_INFRA_ANALISE.md)
3. Verifique as variáveis de ambiente
4. Tente rebuild: `docker-compose build --no-cache`
