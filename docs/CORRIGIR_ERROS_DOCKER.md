# 🔧 Como Corrigir os Erros do Docker

## ✅ Problemas Identificados e Corrigidos

### 1. ❌ Erro: `email-validator is not installed`
**Causa:** Dependência faltando no `requirements.txt`

**✅ Solução:** Adicionei `email-validator` e `pydantic[email]` ao `requirements.txt`

### 2. ❌ Erro: `No 'script_location' key found in configuration`
**Causa:** Arquivos de configuração do Alembic faltando

**✅ Solução:** Criei todos os arquivos necessários do Alembic

---

## 🚀 Passos para Corrigir

### Passo 1: Rebuild do Docker (instalar nova dependência)

```powershell
cd backend

# Parar containers
docker-compose down

# Rebuild da imagem (instala email-validator)
docker-compose build --no-cache

# Subir novamente
docker-compose up -d
```

### Passo 2: Verificar se está funcionando

```powershell
# Ver logs da API
docker-compose logs -f api

# Deve mostrar: "Uvicorn running on http://0.0.0.0:8000"
# SEM erros de email-validator
```

### Passo 3: Testar a API

```powershell
# Testar health check
curl http://localhost:8000/health

# OU abra no navegador:
# http://localhost:8000/docs
```

### Passo 4: Executar Migrations (agora deve funcionar)

```powershell
# Criar migration inicial (se ainda não tiver)
docker-compose exec api alembic revision --autogenerate -m "Initial tables"

# Aplicar migrations
docker-compose exec api alembic upgrade head
```

---

## ✅ Verificação Final

Se tudo estiver OK, você deve ver:

1. ✅ Containers rodando:
   ```powershell
   docker-compose ps
   # Deve mostrar ambos como "Up" e "healthy"
   ```

2. ✅ API respondendo:
   ```powershell
   curl http://localhost:8000/health
   # Deve retornar: {"status":"healthy"}
   ```

3. ✅ Swagger funcionando:
   - Abra: http://localhost:8000/docs
   - Deve mostrar a documentação da API

---

## 🐛 Se Ainda Houver Problemas

### Erro: "email-validator ainda não instalado"

```powershell
# Entrar no container
docker-compose exec api bash

# Instalar manualmente
pip install email-validator

# Sair
exit

# Reiniciar container
docker-compose restart api
```

### Erro: "Alembic ainda não funciona"

```powershell
# Verificar se os arquivos foram criados
ls alembic/
# Deve mostrar: env.py, script.py.mako, versions/

# Verificar configuração
docker-compose exec api cat alembic.ini | grep script_location
# Deve mostrar: script_location = alembic
```

---

## 📝 Resumo dos Comandos

```powershell
# 1. Rebuild
cd backend
docker-compose down
docker-compose build --no-cache
docker-compose up -d

# 2. Verificar
docker-compose logs -f api

# 3. Testar
curl http://localhost:8000/health

# 4. Migrations
docker-compose exec api alembic upgrade head
```

---

**Agora deve funcionar! 🎉**
