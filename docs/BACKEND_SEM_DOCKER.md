# Rodar o backend sem Docker

O erro `open //./pipe/dockerDesktopLinuxEngine: O sistema não pode encontrar o arquivo especificado` significa que **o Docker Desktop não está rodando** (ou não está instalado).

---

## Opção 1: Usar Docker (recomendado)

1. **Abra o Docker Desktop** no Windows (procure "Docker Desktop" no menu Iniciar).
2. Espere o ícone da bandeja indicar que está rodando.
3. No terminal:
   ```powershell
   cd backend
   docker-compose up -d
   ```

---

## Opção 2: Rodar o backend sem Docker (só a API, sem PostgreSQL no Docker)

Você precisa ter **PostgreSQL** instalado e rodando no PC, e ajustar o `.env`.

### 2.1 Instalar PostgreSQL

- Baixe: https://www.postgresql.org/download/windows/
- Instale e anote a senha do usuário `postgres`.
- Crie o banco e o usuário (no pgAdmin ou `psql`):
  ```sql
  CREATE USER economizabr WITH PASSWORD 'economizabr123';
  CREATE DATABASE economizabr OWNER economizabr;
  ```

### 2.2 Ajustar o `.env`

No `backend/.env`, altere a linha do banco para apontar para o **localhost**:

```env
# Troque postgres:5432 por localhost:5432
DATABASE_URL=postgresql://economizabr:economizabr123@localhost:5432/economizabr
```

### 2.3 Rodar a API

```powershell
cd backend
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

A API ficará em **http://localhost:8000**. O app no Chrome já está configurado para usar essa URL.

---

## Resumo

- **Com Docker:** inicie o Docker Desktop e depois `docker-compose up -d` na pasta `backend`.
- **Sem Docker:** instale PostgreSQL, ajuste `DATABASE_URL` no `.env` para `localhost` e rode com `uvicorn` como acima.
