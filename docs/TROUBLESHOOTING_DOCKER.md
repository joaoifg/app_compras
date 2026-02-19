# 🔧 Troubleshooting Docker - Windows

## ❌ Erro: "unable to get image" / "dockerDesktopLinuxEngine: O sistema não pode encontrar o arquivo"

### Causa
O **Docker Desktop não está rodando** no Windows.

### ✅ Solução

1. **Abra o Docker Desktop**
   - Procure "Docker Desktop" no menu Iniciar
   - Clique para abrir
   - Aguarde até aparecer "Docker Desktop is running" na bandeja do sistema

2. **Verifique se está rodando**
   ```powershell
   docker ps
   # Deve retornar uma lista (mesmo que vazia), sem erros
   ```

3. **Tente novamente**
   ```powershell
   cd backend
   docker-compose up -d
   ```

### Se Docker Desktop não abrir:

1. **Reinicie o Docker Desktop**
   - Clique com botão direito no ícone da bandeja
   - "Restart Docker Desktop"

2. **Verifique se WSL2 está instalado** (necessário no Windows)
   ```powershell
   wsl --version
   ```
   Se não tiver, instale: https://aka.ms/wsl2

3. **Reinstale Docker Desktop** (último recurso)
   - Baixe: https://docker.com/products/docker-desktop
   - Desinstale a versão atual
   - Instale a nova versão
   - Reinicie o computador

---

## Alternativa: Rodar Backend SEM Docker

Se não conseguir usar Docker agora, você pode rodar o backend manualmente:

### Opção 1: Usar PostgreSQL Online (Mais Fácil)

Use um PostgreSQL gratuito online:
- **Supabase**: https://supabase.com (grátis)
- **Neon**: https://neon.tech (grátis)
- **Railway**: https://railway.app (grátis com limites)

Depois configure no `.env`:
```env
DATABASE_URL=postgresql://usuario:senha@host:5432/database
```

### Opção 2: Instalar PostgreSQL Localmente

1. **Baixar PostgreSQL**
   - https://postgresql.org/download/windows/
   - Instale normalmente

2. **Criar banco de dados**
   ```sql
   CREATE USER economizabr WITH PASSWORD 'economizabr123';
   CREATE DATABASE economizabr OWNER economizabr;
   ```

3. **Configurar .env**
   ```env
   DATABASE_URL=postgresql://economizabr:economizabr123@localhost:5432/economizabr
   ```

4. **Rodar backend**
   ```powershell
   cd backend
   python -m venv venv
   venv\Scripts\activate
   pip install -r requirements.txt
   uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
   ```

---

## ✅ Verificar se Docker está funcionando

```powershell
# Teste básico
docker --version
docker-compose --version

# Teste de conexão
docker ps

# Teste de pull (baixar imagem)
docker pull hello-world
docker run hello-world
```

Se todos funcionarem, o Docker está OK! ✅
